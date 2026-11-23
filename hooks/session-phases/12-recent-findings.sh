#!/usr/bin/env bash
# Phase 12: Surface recent improvement-log findings to prime for known failure modes.
# Paper evidence: environment bootstrapping = #1 ROI (Lee et al. 2026).
# Expects: $SESSION, $CWD set by parent.

ILOG="$CWD/improvement-log.md"
[ -f "$ILOG" ] || return 0

# Extract last 3 finding headers (### [date] [CATEGORY]: summary)
FINDINGS=$(grep -E '^\#\#\# \[' "$ILOG" | tail -3 | sed 's/"/\\"/g' | tr '\n' '|' | sed 's/|/\\n/g')
[ -z "$FINDINGS" ] && return 0

printf '{"additionalContext":"RECENT FINDINGS (avoid these patterns):\\n%s"}\n' "$FINDINGS"
