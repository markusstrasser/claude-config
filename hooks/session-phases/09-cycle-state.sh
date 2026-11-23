#!/usr/bin/env bash
# Phase 9: Surface CYCLE.md queue state as additionalContext.
# Expects: $CWD set by parent.
# Extracts: phase, queue items, last 3 maintenance entries.
# Target: ≤200 tokens. Drops "Completed This Session" (orientation noise).

CYCLE="$CWD/CYCLE.md"
[ -f "$CYCLE" ] || return 0

CYCLE_STATE=$(python3 -c "
import re, sys
from pathlib import Path

text = Path('$CYCLE').read_text()
lines = []

# Phase line
m = re.search(r'^## Phase:\s*(.+)$', text, re.MULTILINE)
if m:
    lines.append(f'Phase: {m.group(1).strip()}')

# Last tick
m = re.search(r'^## Last tick:\s*(.+)$', text, re.MULTILINE)
if m:
    lines.append(f'Last tick: {m.group(1).strip()}')

# Queue section — extract by heading, not line count
# Find ## Queue and take until next ## (but not ###)
queue_m = re.search(
    r'^## Queue[^\n]*\n(.*?)(?=^## [^#]|\Z)',
    text, re.MULTILINE | re.DOTALL
)
if queue_m:
    queue_text = queue_m.group(1).strip()
    # Take headings and compact list items (ID + short desc only)
    queue_lines = []
    for line in queue_text.split('\n'):
        stripped = line.strip()
        if stripped.startswith('###'):
            queue_lines.append(line)
        elif stripped.startswith('- **'):
            # Truncate after em-dash or first sentence
            m2 = re.match(r'(- \*\*[^*]+\*\*)\s*—?\s*(.*)', stripped)
            if m2:
                title = m2.group(1)
                desc = m2.group(2)
                # Take first clause only (up to first period or 60 chars)
                short = desc[:60].split('.')[0] if desc else ''
                queue_lines.append(f'{title} — {short}' if short else title)
            else:
                queue_lines.append(stripped)
        elif stripped.startswith('- ~~'):
            continue  # skip done items
    if queue_lines:
        lines.append('')
        lines.append('Queue:')
        lines.extend(queue_lines[:15])

# Active gaps (blocked items)
gaps_m = re.search(
    r'^### Active[^\n]*\n(.*?)(?=^###|\Z)',
    text, re.MULTILINE | re.DOTALL
)
if gaps_m:
    gap_lines = []
    for gl in gaps_m.group(1).strip().split('\n'):
        gs = gl.strip()
        if gs.startswith('- **'):
            gm = re.match(r'(- \*\*[^*]+\*\*)', gs)
            gap_lines.append(gm.group(1) if gm else gs[:80])
    if gap_lines:
        lines.append('')
        lines.append('Blocked:')
        lines.extend(gap_lines[:5])

# Last 3 maintenance log entries
maint_m = re.search(
    r'^## Maintenance Log\n(.*?)(?=^## |\Z)',
    text, re.MULTILINE | re.DOTALL
)
if maint_m:
    maint_lines = []
    for ml in maint_m.group(1).strip().split('\n'):
        ms = ml.strip()
        if ms.startswith('- '):
            # date | category | short summary (truncate at 80 chars)
            maint_lines.append(ms[:80])
    if maint_lines:
        lines.append('')
        lines.append('Recent:')
        lines.extend(maint_lines[:3])

if lines:
    print('\n'.join(lines))
" 2>>"$HOME/.claude/hooks/session-init.log")

if [ -n "$CYCLE_STATE" ]; then
    ESCAPED=$(echo "$CYCLE_STATE" | python3 -c 'import sys,json; print(json.dumps("CYCLE STATE:\n" + sys.stdin.read().strip()))' 2>/dev/null)
    echo "{\"additionalContext\": ${ESCAPED}}"
fi
