# Wakeup Cadence & Background Job Discipline

> Incident narratives and history: `~/.claude/references/wakeup-cadence-evidence.md`.

## Background jobs & waiting
- ~15 routines / 24h / account across CronCreate + ScheduleWakeup + RemoteTrigger. Prefer synchronous waits for jobs < 270s (`until <done-test>; do sleep 5; done` or a Monitor) or `launchd` for standing jobs.
- **Background Bash gets reaped** (~2–4 min and ~57 min). Split long work per unit; use `bgrun <name> -- <cmd>` (`~/Projects/skills/bin/bgrun`, or `--launchd` to outlive the terminal) or `lane run` for worktree-isolated workers. Never pipe a background command through `| tail` (kills swallow output). Test file CONTENT, not mere existence.
- Never schedule against self-imposed "revisit by DATE" reminders — trigger on external state or evidence.

## Autonomous runs & escalation
- In autonomous loops, advance real work on each tick (build, verify, red-team, fix tooling hotspots) rather than idling on timers.
- Escalate genuine blockers (spend, irreversible/outward-facing actions, operator-only accounts, structural deadlocks) to loop-root `HUMAN.md` (with `session: <id>`) rather than blocking silently; stop if no front can progress without wasting resources.

## Watching jobs & teammates
- Arm a Monitor when remaining ETA < timeout (caps at 60 min). Pair teammate watches with ground-truth status checks (`lane-stall-watch` for dead/unread teammates; `SendMessage(..., notify_when_idle: true)` for peer sessions).
- Positive-control watcher filters at arm time (matches a synthetic event line AND 0 existing log lines); use `/usr/bin/grep --line-buffered` rather than buffered shell `grep`. Prefer per-item progress lines over wider watches.

## Killing and liveness
- Never `pkill -f` a substring on multi-job trees. Check `pgrep -fl '<pat>' | redact-env` first; prefer recorded PIDs (`ps -o pid=,etime=,stat=,comm= -p <PID>` + `pgrep -P <PID>`).
- Pipe full-argument process listings (`pgrep -fl`, `ps aux`/`-ef`, `ps -o args`) through `redact-env` so environment API keys never enter transcripts.
- When a subagent or lane dies, check its `failureReason` against `~/.claude/references/subagent-death-classes.md` (rate limit, spend limit, 529, auth) before retrying.
