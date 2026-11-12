#!/usr/bin/env bash
set -euo pipefail

if [[ "$#" -ne 1 ]]; then
    echo "Usage: $0 <threshold_percentage>" 1>&2
    exit 1
fi

if [[ ! "$1" =~ ^[0-9]+$ ]]; then
    echo "Error: Threshold must be a whole number (e.g., 80)" >&2
    exit 1
fi

threshold="$1"

tmp_report_file=$(mktemp)

trap 'rm -f "$tmp_report_file"' EXIT

echo "Threshold set to ${threshold}%"
echo "Temp file created at ${tmp_report_file}"

df -hP | tail -n +2 | while read -r fs size used avail use_pct mount; do
    usage_pct="${use_pct%\%}"    

    if [[ "$usage_pct" -gt "$threshold" ]]; then
        echo "ALERT: ${mount} ${fs} usage is ${usage_pct}. Threshold: ${threshold}" >> "$tmp_report_file"
    fi
done

if [[ -s "$tmp_report_file" ]]; then
    echo "---- DISK Space Alerts Found ----" >&2
    cat "$tmp_report_file" >&2
    exit 1
else
    echo "OK. All filesystems are below ${threshold} %"
    exit 0
fi
