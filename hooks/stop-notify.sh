#!/usr/bin/env bash
# stop-notify.sh — classified stop notifications + Ghostty title refresh.
# Stop hook. Notifications are event-driven, not generic "assistant stopped."

trap 'exit 0' ERR
[[ -n "${CLAUDE_HOOK_SMOKE:-}${CODEX_HOOK_COMPAT_SMOKE:-}" ]] && exit 0

INPUT=$(cat)

# Read toggle from config
CONF="$HOME/.claude/cockpit.conf"
notifications="on"
if [[ -f "$CONF" ]]; then
  val=$(grep "^notifications=" "$CONF" 2>/dev/null | head -1 | cut -d= -f2-)
  [[ -n "$val" ]] && notifications="$val"
fi

CLASSIFIED=$(echo "$INPUT" | python3 -c '
import json, os, sys

def first_meaningful_line(message: str) -> str:
    for line in message.splitlines():
        line = line.strip()
        if line and not line.startswith("#"):
            return line[:120]
    return ""

try:
    data = json.load(sys.stdin)
except Exception:
    sys.exit(0)

if data.get("stop_hook_active", False):
    sys.exit(0)

ppid = os.getppid()
cwd = data.get("cwd") or os.getcwd()
# session-init.sh writes the id at the git toplevel (checkpoint_resume.project_root).
sys.path.insert(0, os.path.expanduser("~/Projects/skills/hooks"))
from checkpoint_resume import project_root
sid_path = os.path.join(project_root(cwd), ".claude", "current-session-id")
session_id = ""
if os.path.isfile(sid_path):
    try:
        with open(sid_path) as f:
            session_id = f.read().strip()
    except Exception:
        session_id = ""

cockpit = {}
if session_id:
    cockpit_path = f"/tmp/claude-cockpit-{session_id}"
    if os.path.isfile(cockpit_path):
        try:
            with open(cockpit_path) as f:
                cockpit = json.load(f)
        except Exception:
            cockpit = {}

project = cockpit.get("project") or os.path.basename(cwd) or "?"
cost = float(cockpit.get("cost", 0) or 0)
context_pct = int(cockpit.get("context_pct", 0) or 0)

error_flag = "0"
error_path = f"/tmp/claude-tab-error-{ppid}"
if os.path.isfile(error_path):
    try:
        with open(error_path) as f:
            error_flag = f.read().strip()
    except Exception:
        error_flag = "0"

state_path = f"/tmp/claude-tab-state-{ppid}"
current_state = ""
if os.path.isfile(state_path):
    try:
        with open(state_path) as f:
            current_state = f.read().strip()
    except Exception:
        current_state = ""

last_notify_path = f"/tmp/claude-last-notify-{ppid}"
last_event = ""
if os.path.isfile(last_notify_path):
    try:
        with open(last_notify_path) as f:
            last_event = f.read().strip()
    except Exception:
        last_event = ""

msg = data.get("last_assistant_message", "")
summary = first_meaningful_line(msg) or "Waiting for input"

event = "needs_input"
state = "attention"
title = "Needs Input"
body = summary

if error_flag == "1":
    event = "tests_failed"
    state = "error"
    title = "Tests Failed"
elif current_state == "done":
    event = "background_complete"
    state = "done"
    title = "Background Complete"

notify = event != last_event
try:
    with open(last_notify_path, "w") as f:
        f.write(event)
except Exception:
    pass

print(json.dumps({
    "event": event,
    "state": state,
    "notify": notify,
    "title": title,
    "body": body,
    "project": project,
    "cost_fmt": f"${cost:.2f}",
    "context_pct": context_pct,
}))
' 2>/dev/null)

[[ -z "$CLASSIFIED" ]] && exit 0

STATE=$(echo "$CLASSIFIED" | jq -r '.state // "attention"')
EVENT=$(echo "$CLASSIFIED" | jq -r '.event // "needs_input"')
TITLE=$(echo "$CLASSIFIED" | jq -r '.title // "Needs Input"')
BODY=$(echo "$CLASSIFIED" | jq -r '.body // "Waiting for input"')
PROJECT=$(echo "$CLASSIFIED" | jq -r '.project // "?"')
COST_FMT=$(echo "$CLASSIFIED" | jq -r '.cost_fmt // "$0.00"')
CONTEXT_PCT=$(echo "$CLASSIFIED" | jq -r '.context_pct // 0')
NOTIFY=$(echo "$CLASSIFIED" | jq -r '.notify // false')

# Update Ghostty/Claude state
CLAUDE_PID=$PPID "$HOME/.claude/hooks/tab-color.sh" "$STATE" 2>/dev/null || true

case "$STATE" in
  working) glyph="◐" ;;
  attention) glyph="◆" ;;
  error) glyph="▲" ;;
  done) glyph="●" ;;
  *) glyph="·" ;;
esac
printf '\033]2;%s %s · %s · %s %s%%\007' "$glyph" "$PROJECT" "$TITLE" "$COST_FMT" "$CONTEXT_PCT" 2>/dev/null > /dev/tty || true  # 2> first: a failed /dev/tty open reported itself on every Stop

[[ "$notifications" != "on" ]] && exit 0
[[ "$NOTIFY" != "true" ]] && exit 0

python3 - "$TITLE" "$BODY" <<'PY' 2>/dev/null
import subprocess
import sys

title = sys.argv[1]
body = sys.argv[2]
escaped_body = body.replace("\\", "\\\\").replace('"', '\\"')
escaped_title = title.replace("\\", "\\\\").replace('"', '\\"')
subprocess.Popen(
    ["osascript", "-e", f'display notification "{escaped_body}" with title "{escaped_title}"'],
    stdin=subprocess.DEVNULL,
    stdout=subprocess.DEVNULL,
    stderr=subprocess.DEVNULL,
    start_new_session=True,
)
PY

exit 0
