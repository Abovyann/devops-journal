# Server health report

A bash script that checks CPU load, memory, disk usage and failed systemd services,
compares each value with a threshold (a default, or one you set before running it),
and prints `OK` or `WARNING` for every check. A systemd timer runs it every 15 minutes.

## Checks

| Check | What it measures | Variable | Default |
|-------|------------------|----------|---------|
| CPU | 1-minute load average divided by the number of cores | `LOAD_WARN` | `1.0` |
| Memory | Used memory in %: (MemTotal − MemAvailable) / MemTotal | `MEM_WARN` | `80` |
| Disk | Used space in % for every real filesystem | `DISK_WARN` | `80` |
| Services | Units in the `failed` state (`systemctl --failed`) | none | any failed unit = WARNING |

## Usage

```bash
./health_report.sh                                # default thresholds
LOAD_WARN=2.0 MEM_WARN=90 DISK_WARN=85 ./health_report.sh   # custom thresholds
```

Example output:

```
Health report for NarekA-PC at 2026-12-10 15:41:42
Uptime: 2026-12-10 15:03:19 (up 38 minutes)
CPU       OK    load=0.00 cores=4 load/core=0.00
Memory    OK    used=7%
Disk      OK    / used=1%
Disk      OK    /mnt/c used=64%
Services  OK    no failed units
```

## Exit codes

| Code | Meaning |
|------|---------|
| `0` | All checks OK |
| `1` | At least one WARNING |
| `2` | Script error: a threshold is not a valid number |

## Install with systemd

```bash
sudo install -m 755 health_report.sh /usr/local/bin/health_report.sh
sudo cp systemd/health-report.service systemd/health-report.timer /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now health-report.timer
systemctl list-timers health-report.timer                # next run time
journalctl -u health-report.service -n 20 --no-pager     # see the reports
```

The service uses `SuccessExitStatus=1`, so a run that finds warnings is not marked as a failed unit.

## Testing

**1. CPU warning:** any load is above 0.

```bash
LOAD_WARN=0 ./health_report.sh; echo "rc=$?"
# CPU  WARNING  load/core=0.00 (limit: 0)   ...   rc=1
```

**2. Disk warning:** every disk is above 1%.

```bash
DISK_WARN=1 ./health_report.sh; echo "rc=$?"
# Disk  WARNING  /mnt/c used=64% (limit: 1)   ...   rc=1
```

**3. Failed service:** a unit that always fails (`ExecStart=/bin/false`).

```bash
sudo systemctl start broken-test.service       # fails on purpose
./health_report.sh; echo "rc=$?"
# Services  WARNING  failed: broken-test.service   ...   rc=1
sudo systemctl reset-failed                    # clean up
```

**4. Bad input:**

```bash
MEM_WARN=abc ./health_report.sh; echo "rc=$?"
# MEM_WARN must be a whole number, got 'abc'   rc=2
```

## Lessons learned

1. **`read` inside `$( )` loses the value.** `load1=$(read -r load1 _ < /proc/loadavg)` ran `read` in a subshell, so the outer `load1` was empty and the load was always 0. Fixed with a plain `read -r load1 _ < /proc/loadavg`.
2. **Compare raw numbers, round only for display.** Comparing the rounded `0.00` with the threshold meant the CPU check could never warn on low values. Now awk compares `load / cores` directly.
3. **systemd treats exit 1 as a failure.** After a run with warnings, `health-report.service` itself showed up in `systemctl --failed`, so the next report warned about itself. Fixed with `SuccessExitStatus=1`.
4. **Filter noise at the source.** WSL shows many helper mounts. `df -x overlay -x rootfs` and skipping `/usr/lib/wsl/*` keep only real disks.

