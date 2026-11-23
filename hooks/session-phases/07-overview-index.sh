#!/usr/bin/env bash
# Phase 7: Inject overview INDEX blocks into context.
# Expects: $CWD set by parent.

OVERVIEW_DIR="$CWD/.claude/overviews"
[ -d "$OVERVIEW_DIR" ] || return 0

INDEX_CONTENT=$(python3 -c "
import re, sys
from pathlib import Path

overview_dir = Path('$OVERVIEW_DIR')
blocks = []
for f in sorted(overview_dir.glob('*-overview.md')):
    text = f.read_text()
    m = re.search(r'<!-- INDEX\b(.*?)-->', text, re.DOTALL)
    if m:
        name = f.stem.replace('-overview', '')
        block = m.group(1).strip()
        lines = block.split('\n')
        if len(lines) > 80:
            lines = lines[:80]
            block = '\n'.join(lines) + '\n... (truncated)'
        blocks.append(f'## {name} overview\n{block}')

if blocks:
    print('\n\n'.join(blocks))
" 2>/dev/null)

if [ -n "$INDEX_CONTENT" ]; then
    ESCAPED=$(echo "$INDEX_CONTENT" | python3 -c 'import sys,json; print(json.dumps("CODEBASE STRUCTURE (from overviews):\n" + sys.stdin.read().strip()))' 2>/dev/null)
    echo "{\"additionalContext\": ${ESCAPED}}"
fi
