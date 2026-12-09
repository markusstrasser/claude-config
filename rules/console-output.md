---
paths:
  - "**/*.py"
---

# Console Output Conventions

When writing Python scripts that produce terminal output, follow these patterns.
They work in Claude Code Bash (no TTY), Modal logs, pipes, AND direct terminal.

## Rules

1. **No `\r` carriage returns** — tqdm-style progress bars break in CC Bash and Modal. Use line-based progress instead.
2. **No raw ANSI escape codes** — they waste model tokens when captured. Use `sys.stdout.isatty()` detection or skip colors entirely.
3. **Line-based progress** — print each step on a new line. Show `[3/10]` counters, not spinning bars.

## Helper module

agent-infra has `scripts/common/console.py` (`con.header/ok/warn/fail/kv/table`, `progress`, `status`). Elsewhere, print one line per step.

## Redirected output

When running Python under `nohup`, pipes, or `> file` redirection:
- Agent shells already export `PYTHONUNBUFFERED=1` (`agent-zsh-safe.sh`); launchd jobs and Modal entrypoints do not, so set it there
- Or add `os.environ.setdefault("PYTHONUNBUFFERED", "1")` near the top of long-running scripts
