#!/usr/bin/env bash
# Phase 10: Compute harness version hash for provenance tracking.
# SHA256 of all active harness files (CLAUDE.md, rules, settings.json).
# Written to /tmp for receipt pickup; emitted as additionalContext.
# Expects: $SESSION, $CWD set by parent.

HASH_INPUT=""
for f in \
    "$HOME/.claude/CLAUDE.md" \
    "$CWD/CLAUDE.md" \
    "$HOME/.claude/settings.json" \
    "$CWD/.claude/settings.json"; do
    [ -f "$f" ] && HASH_INPUT+="---$f---$(cat "$f")"
done

# Global rules
for f in "$HOME/.claude/rules/"*.md; do
    [ -f "$f" ] && HASH_INPUT+="---$f---$(cat "$f")"
done

# Project rules
for f in "$CWD/.claude/rules/"*.md; do
    [ -f "$f" ] && HASH_INPUT+="---$f---$(cat "$f")"
done

[ -z "$HASH_INPUT" ] && return 0

HARNESS_HASH=$(printf '%s' "$HASH_INPUT" | shasum -a 256 | cut -c1-16)

# Persist for receipt pickup at session end
echo "$HARNESS_HASH" > "/tmp/session-harness-${SESSION}.txt"

# Also store the file list for diff tracking
FILE_LIST=""
for f in \
    "$HOME/.claude/CLAUDE.md" \
    "$CWD/CLAUDE.md" \
    "$HOME/.claude/settings.json" \
    "$CWD/.claude/settings.json" \
    "$HOME/.claude/rules/"*.md \
    "$CWD/.claude/rules/"*.md; do
    [ -f "$f" ] && FILE_LIST+="$(basename "$f") "
done
echo "$FILE_LIST" > "/tmp/session-harness-files-${SESSION}.txt"
