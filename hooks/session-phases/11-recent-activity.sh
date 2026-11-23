#!/usr/bin/env bash
# Phase 11: Inject recent git activity to eliminate discovery turns.
# Paper evidence: environment bootstrapping = #1 ROI (Lee et al. 2026).
# Expects: $SESSION, $CWD set by parent.

[ -d "$CWD/.git" ] || return 0

RECENT=$(git -C "$CWD" log --oneline -5 --no-decorate 2>/dev/null) || return 0
[ -z "$RECENT" ] && return 0

printf '{"additionalContext":"RECENT COMMITS:\\n%s"}\n' \
    "$(echo "$RECENT" | sed 's/"/\\"/g' | tr '\n' '|' | sed 's/|/\\n/g')"
