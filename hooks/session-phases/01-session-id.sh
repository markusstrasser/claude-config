#!/usr/bin/env bash
# Phase 1: Persist session ID for plan naming, commit hooks, receipts.
# Expects: $SESSION, $CWD set by parent.

mkdir -p "$CWD/.claude"
echo "$SESSION" > "$CWD/.claude/current-session-id"
