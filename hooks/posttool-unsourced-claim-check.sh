#!/bin/bash
# Advisory check for unsourced claims — replaces unreliable prompt hook
# The prompt hook ignored the directory filter and flagged codebase-map.md, etc.
# Bash does the directory filter reliably; grep does the claim check.

# Cross-vendor input: Claude Code passes the envelope on stdin (fields under
# .tool_input, NO CLAUDE_TOOL_* vars); Codex sets CLAUDE_TOOL_INPUT. Reading
# only the env var left this hook silently dead under Claude (file_path empty
# → exit 0 every time). Mirror the healthy pretool-raw-openai-guard pattern.
INPUT="${CLAUDE_TOOL_INPUT:-$(cat)}"
FILE_PATH=$(printf '%s' "$INPUT" | python3 -c "import json,sys
try:
    d=json.load(sys.stdin); ti=d.get('tool_input',d) or {}; print(ti.get('file_path','') or '')
except Exception:
    print('')" 2>/dev/null)
[ -z "$FILE_PATH" ] && exit 0

# Only check files in target directories
case "$FILE_PATH" in
  */research/*|*/decisions/*|*/entities/*|*/derived/*)
    ;;
  *)
    exit 0
    ;;
esac

[ ! -f "$FILE_PATH" ] && exit 0

# Look for lines with quantitative claims lacking source attribution
unsourced=$(grep -nE '[0-9]+(\.[0-9]+)?%|[0-9]{4}-[0-9]{2}-[0-9]{2}|[0-9]+ (variants|genes|stages|files|scripts|tools|cases|patients|samples)' "$FILE_PATH" \
  | grep -vE '\[SOURCE|\[DATA|Evidence:|http|doi\.org|PMID|arxiv|ClinVar|gnomAD|PubMed|---' \
  | head -3)

if [ -n "$unsourced" ]; then
  # Once per file per session: one file drew this 125 times (hook audit 2026-10-24).
  SID=$(printf '%s' "$INPUT" | python3 -c "import json,sys
try: print(json.load(sys.stdin).get('session_id') or 'default')
except Exception: print('default')" 2>/dev/null)
  SEEN="/tmp/unsourced-claim-${SID:-default}"
  mkdir -p "$SEEN" 2>/dev/null
  MARK="$SEEN/$(printf '%s' "$FILE_PATH" | shasum | cut -c1-16)"
  [ -e "$MARK" ] && exit 0
  : > "$MARK"
  echo "ADVISORY — Potential unsourced claims in $(basename "$FILE_PATH"). Check source attribution."
fi
exit 0
