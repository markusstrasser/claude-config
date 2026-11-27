#!/usr/bin/env bash
# Rate-limit notification — StopFailure matcher: rate_limit (exit 3, transient).
# Was: wrote backoff state to agent-state.json for the orchestrator. Orchestrator
# eradicated 2026-06-07; backoff state had no reader.
#
# Throttled 2026-06-13: exit-3 is transient and auto-retried, so a saturated
# rate-limit pool (many concurrent sessions) would fire one "Pop" desktop
# notification PER retry — a storm of popups. We now log every hit (so the true
# rate stays diagnosable) but surface at most ONE notification per COOLDOWN —
# i.e. when an episode starts/persists, not on every collision. No sound.
# exit-6 (billing exhausted) is a separate, non-throttled path: billing-alert.sh.
COOLDOWN=600   # seconds between surfaced notifications (10 min)
[[ -n "${CLAUDE_HOOK_SMOKE:-}${CODEX_HOOK_COMPAT_SMOKE:-}" ]] && exit 0
LOG="$HOME/.claude/logs/rate-limit-hits.log"
STATE="$HOME/.claude/logs/.rate-limit-notify-last"
now=$(date +%s)
echo "$(date -u +%FT%TZ) rate_limit exit3" >> "$LOG" 2>/dev/null || true
last=$(cat "$STATE" 2>/dev/null || echo 0)
case "$last" in ''|*[!0-9]*) last=0 ;; esac
if [ $(( now - last )) -ge "$COOLDOWN" ]; then
  echo "$now" > "$STATE" 2>/dev/null || true
  osascript -e 'display notification "Rate limited (transient, auto-retrying) — throttled 10m" with title "Claude Code"' 2>/dev/null || true
fi
exit 0
