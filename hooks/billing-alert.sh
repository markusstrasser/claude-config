#!/usr/bin/env bash
# Billing-exhaustion notification — StopFailure matcher: billing_error (exit 6).
# Was: also flagged agent-state.json for the orchestrator. Orchestrator eradicated
# 2026-06-07 (only consumer); this is now a pure desktop notification.

osascript -e 'display notification "Billing exhausted — session killed (exit 6). Check subscription." with title "Claude Code" sound name "Funk"' 2>/dev/null || true
exit 0
