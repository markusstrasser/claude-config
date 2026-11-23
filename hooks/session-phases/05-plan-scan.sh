#!/usr/bin/env bash
# Phase 5: Scan for incomplete plans and surface via additionalContext.
# Expects: $SESSION, $CWD set by parent.

PLANS_DIR="$CWD/.claude/plans"
[ -d "$PLANS_DIR" ] || return 0

PLAN_MSG=$(python3 -c "
import re, os, sys
from pathlib import Path

plans_dir = Path('$PLANS_DIR')
incomplete = []
for f in sorted(plans_dir.glob('*.md'), key=lambda p: p.stat().st_mtime, reverse=True):
    try:
        text = f.read_text()
    except OSError:
        continue
    m = re.match(r'^---\n(.*?)\n---\n', text, re.DOTALL)
    if not m:
        continue
    status = ''
    completed = []
    for line in m.group(1).split('\n'):
        if line.startswith('status:'):
            status = line.split(':', 1)[1].strip()
        elif line.startswith('completed_phases:'):
            val = line.split(':', 1)[1].strip()
            if val.startswith('[') and val.endswith(']'):
                completed = [v.strip() for v in val[1:-1].split(',') if v.strip()]
    if status in ('partial', 'running'):
        total = len(re.findall(r'^### Phase', text, re.MULTILINE))
        slug = f.stem
        if len(slug) > 40:
            slug = slug[:37] + '...'
        done = len(completed)
        # Include plan content snippet (body after frontmatter, up to 800 chars)
        body = text[m.end():].strip()
        snippet = body[:800]
        if len(body) > 800:
            snippet += '...'
        incomplete.append(f'PLAN {slug}: {status} ({done}/{total} phases)\nFile: {f}\n{snippet}')

if incomplete:
    # Show most recent incomplete plan with content
    msg = 'INCOMPLETE PLANS — resume from where you left off:\n\n' + '\n\n---\n\n'.join(incomplete[:2])
    print(msg)
" 2>/dev/null)

if [ -n "$PLAN_MSG" ]; then
    ESCAPED=$(echo "$PLAN_MSG" | python3 -c 'import sys,json; print(json.dumps(sys.stdin.read().strip()))' 2>/dev/null)
    echo "{\"additionalContext\": ${ESCAPED}}"
fi
