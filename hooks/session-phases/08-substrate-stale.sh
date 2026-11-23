#!/usr/bin/env bash
# Phase 8: Substrate stale object count injection.
# Emits {"additionalContext": "..."} with stale object count.
# Agent can call query_stale MCP tool for details.
# Expects: $CWD set by parent.

PROJECT=$(basename "$CWD")
SUBSTRATE_DB="$HOME/.claude/knowledge/${PROJECT}.db"

# For meta or projects without a DB, scan all project DBs
if [ "$PROJECT" = "meta" ] || [ ! -f "$SUBSTRATE_DB" ]; then
    STALE_MSG=$(python3 -c "
import sqlite3, sys
from pathlib import Path

kb_dir = Path.home() / '.claude' / 'knowledge'
if not kb_dir.exists():
    sys.exit()

total = 0
detail = []
for db_path in sorted(kb_dir.glob('*.db')):
    try:
        db = sqlite3.connect(str(db_path))
        count = 0
        for tbl in ('assertions', 'evidence', 'artifacts'):
            try:
                c = db.execute(f'SELECT COUNT(*) FROM {tbl} WHERE status = ?', ('stale',)).fetchone()[0]
                count += c
            except Exception:
                pass
        db.close()
        if count > 0:
            total += count
            detail.append(f'{db_path.stem}:{count}')
    except Exception:
        continue

if total > 0:
    print(f'STALE KNOWLEDGE: {total} objects ({\" \".join(detail)}). Use query_stale for details.')
" 2>/dev/null)
else
    STALE_MSG=$(python3 -c "
import sqlite3, sys

try:
    db = sqlite3.connect(sys.argv[1])
    count = 0
    for tbl in ('assertions', 'evidence', 'artifacts'):
        try:
            c = db.execute(f'SELECT COUNT(*) FROM {tbl} WHERE status = ?', ('stale',)).fetchone()[0]
            count += c
        except Exception:
            pass
    db.close()
    if count > 0:
        print(f'STALE KNOWLEDGE: {count} objects in $PROJECT. Use query_stale for details.')
except Exception:
    pass
" "$SUBSTRATE_DB" 2>/dev/null)
fi

if [ -n "$STALE_MSG" ]; then
    ESCAPED=$(echo "$STALE_MSG" | python3 -c 'import sys,json; print(json.dumps(sys.stdin.read().strip()))' 2>/dev/null)
    echo "{\"additionalContext\": ${ESCAPED}}"
fi
