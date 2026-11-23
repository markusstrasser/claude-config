#!/usr/bin/env bash
# Phase 2: Snapshot git status for delta-based stop hooks (uncommitted-warn).
# Files dirty at session start are excluded from stop-hook warnings.
# Expects: $SESSION, $CWD set by parent.

[ -e "$CWD/.git" ] || return 0  # -e: a linked worktree has a .git FILE

git -C "$CWD" status --short > "/tmp/session-baseline-${SESSION}.txt" 2>/dev/null || true
git -C "$CWD" rev-parse HEAD > "/tmp/session-base-sha-${SESSION}.txt" 2>/dev/null || true
# Extended baseline: CLAUDE.md size + plan count (for bloat detection)
[ -f "$CWD/CLAUDE.md" ] && wc -l < "$CWD/CLAUDE.md" > "/tmp/session-baseline-claudemd-${SESSION}.txt" 2>/dev/null || true
ls "$CWD/.claude/plans/" 2>/dev/null | wc -l | tr -d ' ' > "/tmp/session-baseline-plans-${SESSION}.txt" 2>/dev/null || true
