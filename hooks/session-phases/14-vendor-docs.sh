#!/usr/bin/env bash
# Phase 14: Sync vendor docs if in meta project.
# Runs silently in background — doesn't block session startup.

[[ "$CWD" == */Projects/meta ]] || return 0

# Run in background so it doesn't slow session init
"$CWD/scripts/sync-vendor-docs.sh" &>/dev/null &
