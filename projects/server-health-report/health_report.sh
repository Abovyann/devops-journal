#!/usr/bin/env bash
set -euo pipefail

host=$(hostname)
current_date=$(date +"%Y-%m-%d %H:%M:%S")
up="$(uptime -s) ($(uptime -p))"

LOAD_WARN="${LOAD_WARN:-1.0}"
MEM_WARN="${MEM_WARN:-80}"
DISK_WARN="${DISK_WARN:-80}"
warnings=0

if [[ ! "$MEM_WARN" =~ ^[0-9]+$ ]]; then
    echo "MEM_WARN must be a whole number, got '$MEM_WARN'" 1>&2
    exit 2
fi

if [[ ! "$DISK_WARN" =~ ^[0-9]+$ ]]; then
    echo "$DISK_WARN must be a whole number, got '$DISK_WARN'" 1>&2
    exit 2
fi

check_cpu() {
    local load1 cores per_core
    read -r load1 _ < /proc/loadavg
    cores=$(nproc)
    per_core=$(awk -v l="$load1" -v c="$cores" 'BEGIN { printf "%.2f", l / c }')
    if awk -v l="$load1" -v c="$cores" -v b="$LOAD_WARN" 'BEGIN { exit !(l / c > b) }'; then
	echo "CPU    WARNING    load/core=$per_core (limit: $LOAD_WARN)"
	warnings=$((warnings + 1))
    else
	echo "CPU    OK    load=$load1 cores=$cores load/core=$per_core"
    fi
}

check_memory() {
    local used_pct
    used_pct=$(awk '/^MemTotal/ {t=$2} /^MemAvailable/ {a=$2} END {printf "%d", (t-a)*100/t}' /proc/meminfo)
    if [[ "$used_pct" -gt "$MEM_WARN" ]]; then
	echo "Memory    WARNING    used=$used_pct% (limit: $MEM_WARN)"
 	warnings=$((warnings + 1))
    else
	echo "Memory    OK    used=$used_pct%"
    fi
}

check_disk() {
    local use_pct mount pct
    while read -r _ _ _ _ _ use_pct mount; do
	[[ "$mount" == /usr/lib/wsl/* ]] && continue
	pct="${use_pct%\%}"
	if [[ "$pct" -gt "$DISK_WARN" ]]; then
	    echo "Disk    WARNING    $mount used=$pct% (limit: $DISK_WARN)"
	    warnings=$((warnings + 1))
	else
	    echo "Disk    OK    $mount used=$pct%"
	fi
    done < <(df -PT -x tmpfs -x devtmpfs -x overlay -x rootfs | tail -n +2)
}

check_services() {
    local service_name
    service_name=$(systemctl --failed --no-legend --plain | awk '{print $1}' | tr '\n' ' ')
    if [[ -z "$service_name" ]]; then
	echo "Services    OK    no failed units"
    else
	echo "Services    WARNING    failed: $service_name"
	warnings=$((warnings + 1))
    fi
}

echo "Health report for $host at $current_date"
echo "Uptime: $up"
check_cpu
check_memory
check_disk
check_services

if [[ "$warnings" -gt 0 ]]; then
    exit 1
else
    exit 0
fi
