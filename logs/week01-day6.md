# Week 1, Day 6: SSH, jq, repo cleanup

Day spent on topics skipped earlier (SSH, jq, xargs) and on cleaning up the repo.

## 2026-11-30
- **Learned:** `~/.ssh/config` with `IdentityFile` + `IdentitiesOnly`; `known_hosts` protects against MITM; `ssh -v` shows which key is offered.
- **Built:** openssh-server in WSL with a `lab` host alias.
- **Broke:** `IdentityFile` pointed at the `.pub`; it only worked because of ssh-agent.
- **jq basics:** `.`, `.key`, `.[]`, `-r`, `length`; a typo returns `null` with exit 0, so use `jq -e`.

## 2026-12-01
- **Learned:** `authorized_keys` is the server's list of allowed public keys; on directories `x` = enter, `r` = list.
- **Broke:** `authorized_keys` was a directory, so key auth never worked; sshd silently fell back to my password. Proved key-only login with `-o PasswordAuthentication=no`.
- **jq:** `select()`, string interpolation, `[...] | length`, `"null"` (string) vs `null`.

## 2026-12-02
- **Built:** `cpu_alert.sh` (jq + `--argjson` + `@tsv` + `while IFS=$'\t' read`, exit codes 0/1/2).
- **Broke:** jq failing inside `< <( )` is invisible to `set -e`, so the script reported "healthy" (rc=0) on broken JSON. Fixed with `if ! results=$(jq ...)`.
- **Learned:** `<`, `<<<`, `<( )`, loop after a pipe runs in a subshell.

## 2026-12-03 – 2026-12-04
- **Repo cleanup:** reorganized by week with `git mv` (PR #1); fixed missing exec bits with `git update-index --chmod=+x`; added `.gitattributes`, READMEs and a secrets block in `.gitignore` (PR #2).
- **Git learned:** working dir → staging → commit → push; branch + PR flow; reset --soft, restore --staged, push --force-with-lease on my own branch; local vs remote branches, conventional commit messages.
- **Broke:** pushed a branch without committing (Total 0); mixed a feature into a "reorganize" commit, then split it.
- **Found**: backup.sh writes the archive next to the dest folder; Persistent=true does nothing with OnUnitActiveSec.

## 2026-12-07 – 2026-12-08
- **Built: health_report.sh: CPU (load per core) and memory checks, xeit codes 0/1/2.**
- **Learned: xargs (-n1, -t, -P, -print0 / -0); awk printf (%d, %.2f, %%); comparing decimals in awk.**
- **Broke: 'load1=$(read -r ...)' ran read in a subshell and the load was always 0. Fixed with 'read -r load1 _ < /proc/loadavg'.**
- **Broke: CPU check was comparing the rounded value 0.00 and never warned. Fixed by comparing raw numbers**
- **Next: disk check, failed services, systemd timer**

## Next
- xargs, server health report project.

## 2026-12-09 – 2026-12-10
- **Built:** disk check, failed services check, systemd service + 15-min OnCalendar timer.
- **Learned:** df -T and -x for type filtering; continue in loops; systemctl --failed; OnCalendar timer set; timer starts the service with the same name.
- **Broke:** used a broken service on purpose, and the report caught it.
- **Broke:** tried to filter mount types with an if statement, but lines still printed OK. Fixed with df -x.
- **Next:** README, PR.

