# Week 1, Days 1–5: Linux, Bash and Git (backfill)

Condensed from my notes. About 3 h per day.

## Day 1: Defensive bash basics
- **Learned:** file descriptors 0/1/2 and `2>&1`; quoting `"$var"` to stop word splitting; SIGTERM vs SIGKILL; `ping` is ICMP (no ports), use `nc -zv host port` for TCP; `git revert` vs `git reset --hard` on shared branches.
- **Built:** `backup.sh` (timestamped `tar.gz`, argument and directory checks, errors to stderr).
- **Set up:** WSL2, VS Code, ShellCheck, Anki deck, AWS root MFA and a $10 budget alert.
- **Broke:** `mkdir $name` with spaces created 3 folders. Fixed with quotes.

## Day 2: Strict mode, functions, traps
- **Learned:** `set -euo pipefail`; `while IFS= read -r line` instead of `for line in $(cat)`; `local` in functions; `return` is only an exit code (0 = success); `trap '...' EXIT` for cleanup.
- **Built:** `disk_alert.sh` (threshold check with regex, `mktemp` + trap, `df -hP`, `${var%\%}`, exit 0/1).
- **Broke:** `echo "msg" >& 2` (with a space) created a file named `2`. Correct form: `>&2`.

## Day 3: Text processing
- **Learned:** `sort | uniq -c | sort -rn | head` (sort must come before uniq); awk fields, `-F`, patterns, `BEGIN`/`END`; heredocs, `<<EOF` vs `<<'EOF'`.
- **Built:** `log_analyzer.sh` (total requests, top IPs and paths, status codes, bandwidth).
- **Skipped:** `xargs` and `jq`, roadmap Day 3 items. Done later in Day 6 sessions.

## Day 4: Git workflow and hooks
- **Learned:** merge vs rebase, never rebase a shared branch; resolving conflicts and `git rebase --continue`; hooks exit 0 to allow a commit, non-zero to abort; `command -v` over `which`; `grep ... || true` under `set -e`; `core.hooksPath` to version hooks.
- **Built:** `.githooks/pre-commit`, which runs ShellCheck on staged `.sh` files.
- **Broke:** `|| true` ended up inside single quotes, so the hook failed silently. Found with `bash -x`.

## Day 5: Permissions and systemd
- **Learned:** octal permissions (755 / 644 / 600); service unit sections; `Type=oneshot` vs `simple`; absolute paths in `ExecStart`; `daemon-reload` after edits; timers vs cron; `journalctl -u`.
- **Built:** `disk-alert.service` + `disk-alert.timer` (every minute).
- **Broke:** a script with Windows CRLF line endings failed under systemd (`status=127`, `bash\r`). Fixed with `sed -i 's/\r$//'` and `core.autocrlf input`.

## Still unclear / found later
- SSH keys and `~/.ssh/config` were skipped on Day 4. Done in Day 6 sessions.
- The pre-commit hook was committed without the exec bit, so it never ran on fresh clones (fixed in PR #1).
- `Persistent=true` has no effect with `OnUnitActiveSec=` (open).
- `backup.sh` puts the archive next to the destination folder, not inside it (open).
