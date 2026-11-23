#!/usr/bin/env bash
# Phase 3: Export session ID via CLAUDE_ENV_FILE.
# 2026-09-22: dropped CLAUDE_CODE_SUBAGENT_MODEL (pinned the retired claude-sonnet-4-6 for
# nested `claude` runs since 2026-07-07); subagents now inherit their parent's model.
# Expects: $SESSION, $CLAUDE_ENV_FILE set by parent.

[ -n "$CLAUDE_ENV_FILE" ] || return 0

echo "export CLAUDE_SESSION_ID=$SESSION" >> "$CLAUDE_ENV_FILE"
