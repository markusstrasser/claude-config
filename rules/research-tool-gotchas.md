---
paths:
  - "research/**"
---

# Research Tool Gotchas — Third-Party Constraints

Operational limits of external tools we can't fix. Our own MCP gotchas are in the research MCP's `instructions` field (loaded when MCP is active).

> Tool ROUTING (which engine for which need): `~/Projects/skills/research/references/tool-routing.md`; the skill is the single owner.

- **PubMed via S2 — allele-specific queries fail** — S2 keyword matching is noisy for pharmacogenomics allele names (CYP3A4*22). Use Exa for PGx queries.
- **Researcher subagents stop at the turn cap** — `maxTurns: 40` in `~/.claude/agents/researcher.md`; each epoch writes its file first and appends after each check, so a cut run leaves a checkpoint. Give each agent a bounded question, never "find everything".
- **Heavy JS docs (Mintlify/Next.js) resist scraping MCPs** — `curl | perl | rg` is more reliable than WebFetch for these sites.

For the full 2026-05-19 N=60 failure-mode catalogue (museum-URL fetch failures, pretool burst-hook ceiling, spatial-orientation prose inversion, composer/responsory disambiguation, stylized-vs-literal interpretive claims): see `~/Projects/skills/research/references/tool-history.md` §Failure modes worth knowing.
