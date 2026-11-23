# Wakeup Cadence & Autonomous-Run Discipline — local deltas only

> Rules only. Incident narratives, dates and version notes: this file's git history and `~/.claude/references/wakeup-cadence-evidence.md`. The ScheduleWakeup TOOL description carries the interval guidance — not duplicated here.

## Cadence deltas
- ~15 routines / 24h / account across CronCreate + ScheduleWakeup + RemoteTrigger, ALL projects. Prefer a synchronous wait or a launchd job when either can do the job.
- Job < 270s → one synchronous call: `until <done-test>; do sleep 5; done` or a Monitor. ScheduleWakeup #3 in one session for the same job class → wait synchronously.
- `Bash run_in_background` when a live Bash channel exists; ScheduleWakeup only when there isn't (autonomous loops, post-compaction handoffs).
- **Background jobs get reaped** (at ~2-4 min and at ~57 min). Split unbounded work per unit; after ~2 same-shape kills use `bgrun <name> -- <cmd>` (`~/Projects/skills/bin/bgrun`: unbuffered log, `.done` marker with the rc) or `lane run <name> --repo <path> --brief <file>` for worktree-isolated worker lanes (`lane ls|stop|resume|reap`). Quitting the terminal app kills its whole process lineage, `setsid`/`nohup` included; a job that must outlive the terminal runs as `bgrun --launchd <name> -- <cmd>` (`lane run` workers stay exposed). In unattended lanes (`-p`, SDK, CI, cloud) background Bash stops at its `timeout` (default 30 min, max 2 h): pass `timeout` up to 7200000 there; `bgrun` for longer. Never pipe a background command through `| tail` (a kill swallows all output). Live peeks read `<name>.log.tmp`; a watcher on a file that can exist before it is meaningful tests CONTENT, not existence.

## Self-imposed dates are reminders, not timers
Never schedule against a "revisit by DATE" in a finding, ADR, or proposal — only against external state on a real clock (CI, deploy, vendor window). Promotion or cut is evidence- or operator-triggered.

## Productive portfolio, not idle fallback (hook-enforced: `posttool-background-portfolio.sh`)
Every autonomous tick advances a portfolio: build/grind (dispatch, wake on completion) · red-team what landed · verifier-gated search · scout what exists · observe the tooling the session keeps asking for · run the operator's next thought step (`operator-deck next`; do the one whose trigger holds and log it). A tick that only re-arms a timer is the anti-pattern; an idle wakeup is a hang-survival net (1200s+) only. A dependency gates measurement, not building. A closure naming candidates is a handoff: file the successor or refuse in writing. Real gates are money, held-out reserves, irreversible or outward-facing actions, operator-only accounts; HUMAN.md is for those only.

## Escalation is a file, never a block
Append asks to loop-root `HUMAN.md` (feeds the questions view; add a `session: <id>` line); the human answers async. Acting on an `[answered: …]` block leaves a receipt line: `consumed: YYYY-MM-DD <ref> — <what was done / deferred: why>`. Escalate STRUCTURE, not tactics: stale_count ≥2 → change a frame or environment constraint; ≥4 → HUMAN.md. Stop only when the blocker is unresolvable AND no front progresses AND continuing wastes resources — write the ask, then stop. Enforcement marker: `.claude/loop-enforce-no-question-stop`.

## Watching long local jobs
- Arm a Monitor when remaining-ETA < timeout, or set timeout ≥ 1.5× expected wall. Monitor caps at 60 min and does not chain — for longer jobs re-arm per chunk or watch a status-file artifact via a nohup'd poller with Monitor as the notify layer only. A fired monitor still emits a later timeout notification — noise.
- Teammates have no ScheduleWakeup, and their Monitor notifications can batch-queue until a SendMessage arrives — pair watchers with ground-truth status checks; a quiet teammate at a completion boundary may be notification-starved.
- **Messaging a teammate.** A message that must change its current work goes `TaskStop` then `SendMessage`: that resumes it from its transcript with your message as its next prompt. A message that only adds later work can stay queued: an `Agent`-spawned background teammate gets it as its next prompt when its turn ends. An idle teammate, including one dead on a plan limit, can take a plain message as its next prompt at once, and has also left one unread for hours: after a send, confirm within two minutes that its transcript grew (or that `lane-stall-watch` reports no `IDLE_UNREAD`) and `TaskStop` only if it did not. `~/.claude/teams/<team>/inboxes/<name>.json` shows `"read": false` for an unread one.
- **A dead teammate still lists as running or idle.** While teammates run, keep a Monitor on `~/Projects/skills/bin/lane-stall-watch <project-dir>/<session-id>/subagents <lanes…>`. It flags a tool call unanswered past its declared timeout, a model call with no reply, a lane idle at turn end, and a busy lane holding a message unread past 10 min (UNREAD).
- **Waiting on another local Claude session: `SendMessage(..., notify_when_idle: true)`** — one-shot native idle notice, no polling, no timer. Prefer it over ScheduleWakeup/Monitor when the thing you wait on is a peer session (`ListAgents` names it). Bypass-permission sessions may hold inbound peer messages for approval, so a silent peer can be a held delivery, not a dead one.
- Positive-control every watcher filter at arm time: (1) the pattern matches a synthetic event line; (2) it matches 0 lines of the log as it stands. Refuse to arm otherwise. Run the control through the armed pipeline while its source stays open: a one-shot run hides a stage that holds lines back. Filter with `/usr/bin/grep --line-buffered`: the tool shell's `grep` is a function around the harness's bundled ugrep and passes nothing on until its input ends.
- Prefer making the JOB observable (per-item progress lines) over wider watches.

## Killing and liveness
- Never `pkill -f` a substring on multi-job trees. `pgrep -fl '<pat>' | redact-env` first and read every match; anchor to a unique token; prefer the launch-recorded PID.
- Liveness: a quiet log + empty pgrep is grounds to CHECK, never a verdict. `ps -o pid=,etime=,stat=,comm= -p <recorded PID>` plus its child tree (`pgrep -P <PID>`) decides.
- Full-argument process listings (`pgrep -fl`, `ps aux`/`-ef`/`-p`, `ps -o args`) go through `redact-env`: a raw listing prints each process's environment, API keys included, into the transcript. `pretool-secret-output-guard.py` blocks the raw forms.

## Subagent death classes
When a subagent or lane dies, parse its failureReason against `~/.claude/references/subagent-death-classes.md` (rate limit, spend limit, 529, auth, sleep, content-classifier stop) before any nudge or re-dispatch. An account-dead or incident-dead fleet is never an idle parent.
