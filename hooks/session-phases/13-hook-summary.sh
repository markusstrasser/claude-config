#!/usr/bin/env bash
# Phase 13: RETIRED 2026-07-10 — was injecting global 24h hook-trigger counts into
# every SessionStart (HOOK TRIGGERS: …). Dominated by other repos' traffic; not
# actionable in-session. Telemetry stays in ~/.claude/hook-triggers.jsonl;
# query on demand (`just` / rg), don't tax every session start.
# Expects: nothing. Always silent.
return 0 2>/dev/null || exit 0
