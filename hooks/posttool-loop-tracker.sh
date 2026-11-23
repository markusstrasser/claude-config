#!/usr/bin/env bash
# posttool-loop-tracker.sh — track pending ScheduleWakeup/CronCreate for statusline 🔁 badge
# PostToolUse hook (matcher: ScheduleWakeup|CronCreate). Writes loop state file:
#   /tmp/claude-tab-loop-$PPID  format: until_epoch|reason|prompt
# Statusline shows 🔁 while until_epoch > now (a wakeup is armed).
trap 'exit 0' ERR

STDIN=$(cat)
TOOL=$(echo "$STDIN" | jq -r '.tool_name // ""' 2>/dev/null)

case "$TOOL" in
  ScheduleWakeup)
    delay=$(echo "$STDIN" | jq -r '.tool_input.delaySeconds // 0' 2>/dev/null | cut -d. -f1)
    reason=$(echo "$STDIN" | jq -r '.tool_input.reason // ""' 2>/dev/null | tr '|\n' ' ' | head -c 60)
    prompt=$(echo "$STDIN" | jq -r '.tool_input.prompt // ""' 2>/dev/null | tr '|\n' ' ' | head -c 100)
    until_ts=$(( $(date +%s) + ${delay:-0} ))
    printf '%s|%s|%s\n' "$until_ts" "$reason" "$prompt" > "/tmp/claude-tab-loop-$PPID" 2>/dev/null || true
    ;;
  CronCreate)
    # Recurring cron: no expiry we can compute locally — mark as standing (until=far future)
    prompt=$(echo "$STDIN" | jq -r '.tool_input.prompt // .tool_input.command // ""' 2>/dev/null | tr '|\n' ' ' | head -c 100)
    sched=$(echo "$STDIN" | jq -r '.tool_input.schedule // .tool_input.cron // ""' 2>/dev/null | head -c 30)
    printf '9999999999|cron %s|%s\n' "$sched" "$prompt" > "/tmp/claude-tab-loop-$PPID" 2>/dev/null || true
    ;;
esac

exit 0
