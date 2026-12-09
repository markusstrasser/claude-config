# Wakeup Cadence & Background Job Discipline

> Incident history: `~/.claude/references/wakeup-cadence-evidence.md`.

- **Routine budget:** ~15 routines / 24h / account across CronCreate + ScheduleWakeup + RemoteTrigger. Use synchronous waits for <270s jobs (`Monitor` or short loop) and `launchd` for standing jobs; never schedule self-imposed "revisit by DATE" reminders.
- **Background Bash gets reaped** (~2–4 min and ~57 min). Use `bgrun <name> -- <cmd>` (`--launchd` to outlive terminal) or `lane run` for long/isolated work. Never pipe background commands through `| tail`; check file content, not mere existence.
- **Watching jobs & teammates:** Arm a `Monitor` when ETA < 60 min; positive-control filters at arm time (matches a synthetic event line AND 0 existing log lines) and use `/usr/bin/grep --line-buffered`. Pair teammate watches with `lane-stall-watch` or `SendMessage(..., notify_when_idle: true)`.
- **Confirm a detached launch started before waiting on it:** within a minute, read the job's first progress artifact (a lane's `~/.cache/lanes/<name>.json` and growing log). `bgrun --launchd … lane run` hides a lane preflight refusal (exit 2) in bgrun's log. The lane writes `<name>.done` with `EXIT=2` for a refusal (skills ecb2747), but a refused re-run of a finished name keeps its old `.done`. Waits also fire on a flat log, not only on done.
- **Killing & liveness:** Never `pkill -f` a substring on multi-job trees (`pgrep -fl` / recorded PIDs first). Pipe `ps -E`/`ps eww`/`ps axE` through `redact-env`. Before retrying a dead subagent/lane, check `failureReason` against `~/.claude/references/subagent-death-classes.md` (and on session-limit kills, wait past the reset clock).
