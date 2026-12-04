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

## Next
- xargs, server health report project.
