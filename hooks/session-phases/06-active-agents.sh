#!/usr/bin/env bash
# Phase 6: Register in active-agents.json + surface live peer work-claims.
# Expects: $SESSION, $CWD, $PPID set by parent.
#
# Variables are passed to Python via the ENVIRONMENT (export + os.environ),
# NEVER interpolated into the Python source. Source interpolation broke on /
# allowed injection from paths containing quotes, $(), or ; (cross-project
# paths are untrusted) — flagged by both models in the 2026-05-29 close-review.
# Quoted heredocs (<<'PYEOF') keep the Python literal.

export AGENTS_FILE="$HOME/.claude/active-agents.json"
export SESSION CWD PPID
: "${CWD:=$PWD}"

# (1) Register this session + GC stale/dead entries. Atomic write (tmp+rename)
#     so a concurrent start can't observe a half-written file.
python3 - <<'PYEOF' 2>/dev/null
import json, os, time
from pathlib import Path

agents_file = Path(os.environ.get("AGENTS_FILE", ""))
session = os.environ.get("SESSION", "")
cwd = os.environ.get("CWD", "")
try:
    ppid = int(os.environ.get("PPID", "0"))
except ValueError:
    ppid = 0
now = time.time()
ttl = 7200  # 2 hours

entries = []
if agents_file.exists():
    try:
        entries = json.loads(agents_file.read_text())
        entries = [e for e in entries if now - e.get("started_at", 0) < ttl]
        alive = []
        for e in entries:
            try:
                os.kill(e["pid"], 0)
                alive.append(e)
            except PermissionError:
                alive.append(e)  # exists but not ours — keep (EPERM != dead)
            except (OSError, ProcessLookupError, KeyError, TypeError):
                continue
        entries = alive
    except (json.JSONDecodeError, OSError):
        entries = []

entries = [e for e in entries if e.get("session_id") != session]
entries.append({
    "session_id": session,
    "project": os.path.basename(cwd),
    "cwd": cwd,
    "started_at": now,
    "pid": ppid,
})
try:
    tmp = agents_file.with_name(agents_file.name + ".tmp.%d" % os.getpid())
    tmp.write_text(json.dumps(entries, indent=2))
    os.replace(tmp, agents_file)  # atomic — prevents corrupt/partial reads
except OSError:
    pass
PYEOF

# (2) SessionStart context: live work-claims for THIS project only.
# Peer-session existence/isolate nudge is owned by sessionstart-peer-session-warn.sh
# (lsof + work visibility) — do NOT re-list peers here (duplicate noise, 2026-07-10).
AGENTS_MSG=$(python3 - <<'PYEOF' 2>/dev/null
import json, os, time, glob
from pathlib import Path

session = os.environ.get("SESSION", "")
cwd = os.environ.get("CWD", "")
now = time.time()
parts = []

# Live work-claims (claim_work.py discoverability). Read <cwd>/.claude/active_work/*.json
# directly — self-contained, no project import. Liveness = file mtime within TTL.
# Surfacing live peer claims closes the prompt-injected-plan collision gap (2026-05-29).
try:
    ttl = int(os.environ.get("CLAIM_TTL_MINUTES", "30")) * 60
    claims = []
    for f in glob.glob(os.path.join(cwd, ".claude", "active_work", "*.json")):
        try:
            if now - os.path.getmtime(f) > ttl:
                continue
            c = json.loads(Path(f).read_text())
        except Exception:
            continue
        if c.get("session_id") == session:
            continue
        plans = c.get("plan_paths") or []
        plan = os.path.basename(plans[0]) if plans else "(no plan)"
        scope = (c.get("scope_note") or "").strip()
        age = int((now - os.path.getmtime(f)) / 60)
        label = plan + ((" — " + scope) if scope else "")
        claims.append("%s (pid %s, %dm ago)" % (label, c.get("pid", "?"), age))
    if claims:
        parts.append("LIVE WORK-CLAIMS (this project — coordinate / partition, "
                     "do not duplicate): " + "; ".join(claims))
except Exception:
    pass

if parts:
    print("\n".join(parts))
PYEOF
)

if [ -n "$AGENTS_MSG" ]; then
    ESCAPED=$(printf '%s' "$AGENTS_MSG" | python3 -c 'import sys,json; print(json.dumps(sys.stdin.read().strip()))' 2>/dev/null)
    [ -n "$ESCAPED" ] && echo "{\"additionalContext\": ${ESCAPED}}"
fi
