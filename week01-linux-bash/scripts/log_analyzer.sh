#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <path_to_access_log>" >&2
    exit 1
fi

log_file="$1"

if [[ ! -f "$log_file" || ! -r "$log_file" ]]; then
    echo "File $log_file is not readable or does not exist" >&2
    exit 1
fi

echo ''
echo "==========LOG ANALYSIS REPORT=========="
echo ''
total_requests=$(wc -l < "$log_file")

echo "Total Requests: ${total_requests}"
echo ""

echo "--- TOP 3 CLIENT IPS ---"
awk '{print $1}' "$log_file" | sort | uniq -c | sort -rn | head -n 3
echo ""

echo "--- TOP 3 REQUESTED PATHS ---"
awk '{print $7}' "$log_file" | sort | uniq -c | sort -rn | head -n 3
echo ""

echo "--- HTTP STATUS CODES ---"
awk '{print $9}' "$log_file" | sort | uniq -c | sort -rn 
echo ""

echo "--- TOTAL BANDWIDTH ---"
awk '{sum += $10} END {printf "Total Data Transferred: %.2f KB\n", sum / 1024}' "$log_file"
echo ""
