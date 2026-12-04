---
paths:
  - ".claude/plans/**"
---

# Plan Review Gate

Before writing or executing a **high-blast-radius** plan or design, settle what probes and quick tests can settle, then review only what remains: premises no probe settles, shared interfaces/contracts, and costly or irreversible steps. Continue already-authorized implementation after resolving findings; otherwise present a concrete decision to the user.

## When to run cross-model review

**Run when ALL hold:**
- New non-trivial design (3+ phases or spans 2+ projects, adds a dependency/architectural pattern, or takes >1 session to reverse)
- Load-bearing uncertainty remains that local probes/tests cannot settle

**Always run for:**
- Retiring an actively used scientific capability (stage or dataset)
- First paid or irreversible launch of a new execution route (use a repo-access reviewer tracing actual code, not prose-only review)

**Skip when:**
- Small/single-phase work, plumbing, CLI/packaging, docs, cleanup/deletions, or anything whose failures show up in local tests within the session.
- Cap review at 2 rounds unless a P0/P1 semantic defect remains open.

## Grounding checks for plans

- **Probe-backed numbers:** Any count, line, or size feeding an owner decision cites the command that produced it (or says unprobed).
- **Liveness:** Before refactoring or converting named functions/handlers, grep for production call sites. Targets referenced only by their own definition and tests are dead code — delete them, don't convert them.
- **Joins:** Before proposing a cross-entity join on a field (`id`, `claim_id`, etc.), grep and read both declarations and the actual mapping/caller. Verify key format, direction, and a live consumer empirically — reviewers reading prose miss broken joins.

## Review loop discipline (cap churn)

- **Disposition-only R1:** R0 reviews `BASE..R0`; R1 uses one reviewer to check only R0 `BLOCK` dispositions and regressions in `R0..R1` (no re-fishing across `BASE..R1`). Cap at 2 rounds; new exotic edge cases found at R1 log as follow-ups.
- **Coordinator owns triage:** Reviewers report; the parent/coordinator decides `BLOCK` vs `FOLLOW_UP` (never lock downgrades to the reviewer). `BLOCK` = real/smoke crash, wrong output on realistic in-scope inputs, contract/safety violation, or broken test/receipt; synthetic adversarial pathologies and untouched pre-existing bugs log as follow-ups. Freeze scope on fix rounds instead of rewriting adjacent subsystems.
- **Fail-fast pre-gate:** Require exit `0` on all local gate and smoke receipts before launching a review.

Dated evidence: `~/.claude/references/plan-review-gate-evidence.md`.
