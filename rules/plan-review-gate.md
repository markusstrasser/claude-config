---
paths:
  - ".claude/plans/**"
---

# Plan Review Gate

Settle everything quick probes and local tests can decide before spending cross-model review. Review **only** what cannot be verified quickly and decisively locally: unprobed premises, shared contracts, silent math/domain errors that survive local tests, and costly or irreversible steps. Continue already-authorized work after resolving findings.

## When to review (and when to skip)

- **Review only when:** (1) a costly/irreversible first launch of a new execution route (use one repo-access reviewer tracing actual code, not prose-only review), (2) retiring an actively used scientific stage or dataset, or (3) a multi-phase/multi-repo design still carries load-bearing uncertainty that local probes cannot settle.
- **Skip review for:** small/single-phase work, plumbing, CLI/packaging, docs, cleanup, or anything whose failures show up decisively in local tests within the session. Cap at 2 rounds unless a P0/P1 semantic defect remains open.

## Grounding checks (always cheap — run before proposing)

- **Probe-backed numbers:** Cite the command behind any count, line, or size feeding an owner decision (or mark `unprobed`).
- **Liveness:** Grep production call sites before refactoring; targets only in their own definition and tests are dead code — delete them.
- **Joins:** Before proposing a cross-entity join (`id`, `claim_id`, etc.), inspect both declarations and a live consumer empirically.

## Review loop discipline (cap churn)

- **Disposition-only R1:** R0 reviews `BASE..R0`; R1 uses one reviewer to check only R0 `BLOCK` dispositions and regressions in `R0..R1` (no re-fishing across `BASE..R1`). Cap at 2 rounds; new exotic edge cases found at R1 log as follow-ups.
- **Coordinator owns triage:** Reviewers report; the parent/coordinator decides `BLOCK` vs `FOLLOW_UP` (never lock downgrades to the reviewer). `BLOCK` = real/smoke crash, wrong output on realistic in-scope inputs, contract/safety violation, or broken test/receipt; synthetic adversarial pathologies and untouched pre-existing bugs log as follow-ups. Freeze scope on fix rounds instead of rewriting adjacent subsystems.
- **Fail-fast pre-gate:** Require exit `0` on all local gate and smoke receipts before launching a review.

Dated evidence: `~/.claude/references/plan-review-gate-evidence.md`.
