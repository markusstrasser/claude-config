# llmx Transport Routing — hard rules only

Flags/patterns: **llmx-guide**. Model/cosigner picks & prices: **model-guide**. Live models: `llmx info` (mirror: `~/.claude/cache/llmx-routing.json`). History: `~/.claude/references/llmx-routing-evidence.md`.

- Prompt is POSITIONAL in `llmx chat`; `-p` is `--provider` (`llmx vision` inverts this). Always `-o FILE`, never `> file`.
- **Claude: subscription only** (default / `--subscription`); metered API requires explicit `-p anthropic-direct`.
- **GPT:** default `gpt-6.2-astra` via `--subscription` (`$0`; Sol is the GPT worker for implementation, plumbing, extraction and measurement that a test or rerun checks; conceptual work (design, audits of what to delete or simplify, architecture, research synthesis) goes to Astra `xhigh` or Neon `xhigh` with an Astra `max` check, never Sol alone; repo scout uses Astra low, falling back to Sol high on limit). Headless `codex` runs at Standard tier via `~/.local/bin/codex` (`codex-tier-shim`) — name a faster tier only when Markus asks.
- **Gemini:** `-p agy -m MODEL -e EFFORT` uses Antigravity quota (`agy models`); metered API is `-p google` (supports `--flex`).
- **DeepSeek:** V4.1 Flash on LithosAI only (`llmx chat -p lithosai`, thinking `high`; `-m deepseek-flash-fast` for fan-out, avoid `-ultra` concurrency 429s; agentic lanes `--worker opencode`, exit 86 = balance exhausted). Never `deepseek-chat` or V4-Flash/Pro.
- **Reviews:** Astra or Opus only (never Cursor or Grok). When Astra's plan binds, move reviews to Opus on Claude subscription (`--worker claude`, `LANE_CLAUDE_MODEL=opus LANE_CLAUDE_EFFORT=high`, cap 4). Reserve metered OpenAI API (`--auth api`, or `CODEX_API_KEY="$OPENAI_API_KEY_METERED"`) for critical reviews/judge/ratchet; probe plan with `llmx chat --subscription -m gpt-6.2-astra`.
- **Exit codes:** `6` = billing/plan limit exhausted (never retry; read reset time); `7` = local $10/day metered cap (continue on subscription; never set `LLMX_SPEND_OVERRIDE=1`); `3` = transient rate limit (llmx retries itself); `2` = retired model pin.
- High/xhigh reasoning: pass `--timeout 1800`–`3600`, run in background with `-o`. Never silently downgrade model on error; read exit code + stderr first. High-volume lean calls (`--lean`, `--session KEY`): see **llmx-guide**.
