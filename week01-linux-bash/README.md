# Week 1: Linux, Bash and Git for automation

All scripts use `set -euo pipefail`, send errors to stderr and pass ShellCheck.

## Scripts

| Script | What it does | Usage | Exit codes |
|--------|--------------|-------|------------|
| [`backup.sh`](scripts/backup.sh) | Creates a timestamped `.tar.gz` archive of a directory | `./backup.sh <source_dir> <dest_dir>` | `0` archive created · `1` wrong argument count or source is not a directory |
| [`disk_alert.sh`](scripts/disk_alert.sh) | Checks every filesystem from `df` and alerts (to stderr) when usage is above the threshold | `./disk_alert.sh <threshold_percent>` | `0` all filesystems below threshold · `1` alert found, wrong argument count, or threshold not a whole number |
| [`log_analyzer.sh`](scripts/log_analyzer.sh) | Reports on an Nginx access log: total requests, top 3 IPs, top 3 paths, status codes, bandwidth | `./log_analyzer.sh <access_log>` | `0` report printed · `1` wrong argument count, or file missing or unreadable |
| [`cpu_alert.sh`](scripts/cpu_alert.sh) | Alerts on **running** servers whose CPU is at or above the threshold, read from a JSON file with `jq` | `./cpu_alert.sh <json_file> <threshold>` | `0` no alerts · `1` alerts found · `2` bad arguments, missing or empty file, invalid JSON, or `jq` not installed |

Test data for `cpu_alert.sh` is in [`tests/fixtures/`](tests/fixtures/):

```bash
./scripts/cpu_alert.sh tests/fixtures/servers.json 70; echo "rc=$?"      # 2 alerts, rc=1
./scripts/cpu_alert.sh tests/fixtures/bad_servers.json 70; echo "rc=$?"  # rc=2
```

## systemd: run disk_alert.sh every minute

```bash
sudo install -m 755 scripts/disk_alert.sh /usr/local/bin/disk_alert.sh
sudo cp systemd/disk-alert.service systemd/disk-alert.timer /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now disk-alert.timer
systemctl list-timers disk-alert.timer
journalctl -u disk-alert.service -n 20
```

## Known issues

- `backup.sh` writes the archive **next to** `<dest_dir>` instead of inside it (`/backups-name_ts.tar.gz` instead of `/backups/name_ts.tar.gz`).
- `disk-alert.timer` sets `Persistent=true`, which has no effect with `OnUnitActiveSec=`.
- `.githooks/pre-commit` loops over `$staged_scripts` unquoted, so file names with spaces break it.
