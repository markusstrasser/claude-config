#!/usr/bin/env bash
# Phase 10: Compute harness version hash for provenance tracking.
# SHA256 of all active harness files (CLAUDE.md, rules, settings.json).
# Written to /tmp for sessionend-log.sh pickup.
# Expects: $SESSION, $CWD set by parent.

FILES=()
for f in \
    "$HOME/.claude/CLAUDE.md" \
    "$CWD/CLAUDE.md" \
    "$HOME/.claude/settings.json" \
    "$CWD/.claude/settings.json" \
    "$HOME/.claude/rules/"*.md \
    "$CWD/.claude/rules/"*.md; do
    [ -f "$f" ] && FILES+=("$f")
done

[ "${#FILES[@]}" -eq 0 ] && return 0

# Single shasum invocation over all active files (avoids per-file bash cat loops).
HARNESS_HASH=$(shasum -a 256 "${FILES[@]}" 2>/dev/null | shasum -a 256 | cut -c1-16)
echo "$HARNESS_HASH" > "/tmp/session-harness-${SESSION}.txt"

FILE_LIST=""
for f in "${FILES[@]}"; do
    FILE_LIST+="${f##*/} "
done
echo "$FILE_LIST" > "/tmp/session-harness-files-${SESSION}.txt"
