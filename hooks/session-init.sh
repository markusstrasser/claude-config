#!/usr/bin/env bash
# session-init.sh — SessionStart hook orchestrator.
# Sources per-phase scripts from ~/.claude/hooks/session-phases/
# Each phase runs with timing isolation — one failure doesn't block others.
# Fails open (exit 0 on any error).

trap 'printf "{}\n"; exit 0' ERR

INPUT=$(cat)

IFS=$'\t' read -r SESSION CWD < <(printf '%s' "$INPUT" | python3 -c '
import json, sys
try:
    data = json.load(sys.stdin)
except Exception:
    data = {}
s = str(data.get("session_id", "") or "").replace("\t", " ").replace("\n", " ")
c = str(data.get("cwd", "") or "").replace("\t", " ").replace("\n", " ")
print(f"{s}\t{c}")
' 2>/dev/null || printf '\t\n')

[ -z "$SESSION" ] || [ -z "$CWD" ] && { printf '{}\n'; exit 0; }

# Per-project state (.claude/current-session-id, plans, overviews, git baseline) lives at the
# git toplevel; a session started or resumed in a subdirectory otherwise scatters it into
# <subdir>/.claude/. One definition of the root: skills/hooks/checkpoint_resume.py.
ROOT="$(python3 "$HOME/Projects/skills/hooks/checkpoint_resume.py" project-root "$CWD" 2>/dev/null || true)"
[ -n "$ROOT" ] && CWD="$ROOT"

export SESSION CWD

# Source each phase script in order.
# Each script can emit {"additionalContext": "..."} on stdout.
# Errors in individual phases are caught and logged, not propagated.
PHASES_DIR="$HOME/.claude/hooks/session-phases"
if [ -d "$PHASES_DIR" ]; then
    PHASE_OUT="$(mktemp "${TMPDIR:-/tmp}/codex-session-init.XXXXXX")"
    trap 'rm -f "$PHASE_OUT"; exit 0' EXIT
    trap 'rm -f "$PHASE_OUT"; printf "{}\n"; exit 0' ERR
    for phase in "$PHASES_DIR"/[0-9]*.sh; do
        [ -f "$phase" ] || continue
        # Source with error isolation — trap prevents ERR from killing parent
        (source "$phase") >>"$PHASE_OUT" 2>/dev/null || true
    done
    python3 - "$PHASE_OUT" <<'PY'
import json
import sys

parts: list[str] = []
with open(sys.argv[1], encoding="utf-8", errors="replace") as f:
    for raw in f:
        line = raw.strip()
        if not line:
            continue
        try:
            obj = json.loads(line)
        except json.JSONDecodeError:
            parts.append(line)
            continue
        if isinstance(obj, dict):
            ctx = obj.get("additionalContext")
            if isinstance(ctx, str) and ctx.strip():
                parts.append(ctx.strip())
        else:
            parts.append(line)

if parts:
    context = "\n\n".join(parts)
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": context}}))
else:
    print("{}")
PY
    rm -f "$PHASE_OUT"
else
    printf '{}\n'
fi

# Reset tab color to idle
CLAUDE_PID=$PPID "$HOME/.claude/hooks/tab-color.sh" idle 2>/dev/null || true

exit 0
