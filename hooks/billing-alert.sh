#!/usr/bin/env bash
# Billing-exhaustion notification — StopFailure matcher: billing_error (exit 6).
# Silent during hook smoke tests so `just smoke` / `hooks_smoke.py` never spam fake
# "Billing exhausted" desktop alerts. Logs real triggers with session/cwd for forensics.

[[ -n "${CLAUDE_HOOK_SMOKE:-}${CODEX_HOOK_COMPAT_SMOKE:-}" ]] && exit 0

INPUT=$(cat 2>/dev/null || true)
META=$(printf '%s' "$INPUT" | python3 -c '
import json, os, sys
try:
    d = json.loads(sys.stdin.read() or "{}")
except Exception:
    d = {}
cwd = str(d.get("cwd") or "")
proj = os.path.basename(cwd.rstrip("/")) or "?"
sid = str(d.get("session_id") or "")[:12]
err = str(d.get("error") or d.get("error_details") or "")[:160].replace("\n", " ")
print(f"{proj}\t{sid}\t{cwd}\t{err}")
' 2>/dev/null || printf '?\t\t\t\n')

IFS=$'\t' read -r PROJ SID CWD ERR <<< "$META"
mkdir -p "$HOME/.claude/logs" 2>/dev/null || true
printf '%s billing_error proj=%s sid=%s cwd=%s err=%s\n' \
  "$(date -u +%FT%TZ)" "$PROJ" "$SID" "$CWD" "$ERR" >> "$HOME/.claude/logs/billing-alerts.log" 2>/dev/null || true

osascript -e "display notification \"Billing exhausted in ${PROJ} (${SID:-?}) — check subscription/auth.\" with title \"Claude Code\" sound name \"Funk\"" 2>/dev/null || true
exit 0
