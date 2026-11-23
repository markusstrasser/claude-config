#!/usr/bin/env bash
# tab-color.sh — Set Ghostty tab state with restrained 4-state grammar.
# Usage: tab-color.sh <state>
# States: working, attention, error, done, idle
# Toggle: set tab_colors=off in ~/.claude/cockpit.conf

STATE="${1:-idle}"

CONF="$HOME/.claude/cockpit.conf"
if [[ -f "$CONF" ]]; then
  tc=$(grep "^tab_colors=" "$CONF" 2>/dev/null | head -1 | cut -d= -f2-)
  [[ "$tc" == "off" ]] && exit 0
fi

PID="${CLAUDE_PID:-$PPID}"
STATE_FILE="/tmp/claude-tab-state-$PID"
PREV_STATE=""
if [[ -f "$STATE_FILE" ]]; then
  PREV_STATE=$(cat "$STATE_FILE" 2>/dev/null || true)
fi

echo "$STATE" > "$STATE_FILE" 2>/dev/null || true

# When starting work: reset error flag, write prompt timestamp, clear last notification
if [[ "$STATE" == "working" ]]; then
  echo 0 > "/tmp/claude-tab-error-$PID" 2>/dev/null || true
  date +%s > "/tmp/claude-tab-prompt-$PID" 2>/dev/null || true
  rm -f "/tmp/claude-last-notify-$PID" 2>/dev/null || true
  rm -f "/tmp/claude-tab-perm-$PID" 2>/dev/null || true
fi

# BEL only on actual state transitions that need attention.
if [[ "$STATE" != "$PREV_STATE" && "$STATE" =~ ^(attention|error|done)$ ]]; then
  printf '\a' > /dev/tty 2>/dev/null || true
fi

exit 0
