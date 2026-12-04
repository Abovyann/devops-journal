# DevOps in 12 Weeks: Learning Journal

This is my hands-on journal following a 12-week junior DevOps roadmap, at my own pace. Built in public.
Every script, unit file and config here was written, broken on purpose and debugged by me.

## Environment

Ubuntu on WSL2 · Bash · ShellCheck · Git hooks · systemd

## Weeks

| Week | Topic | Highlights |
|------|-------|------------|
| [01](week01-linux-bash/) | Linux, Bash, Git | Defensive bash (`set -euo pipefail`, `trap`), log analysis with awk, jq, systemd services and timers, ShellCheck pre-commit hook |

## Projects

Week 1: Server health report (soon)

## Repo conventions

- **Pre-commit hook:** every staged `.sh` file is checked with ShellCheck. Enable it after cloning:
  ```bash
  git config core.hooksPath .githooks
  ```
- **Every change goes through a branch and a pull request.** Never pushed to `main` directly.
- **Commits follow [Conventional Commits](https://www.conventionalcommits.org/):** `feat:`, `fix:`, `docs:`, `test:`, `chore:`.
- **Line endings** are forced to LF by `.gitattributes`, because CRLF breaks bash scripts.

## Daily logs

Daily logs of what I learned, built and broke live in [`logs/`](logs/).
