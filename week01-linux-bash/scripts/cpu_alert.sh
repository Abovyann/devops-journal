#!/usr/bin/env bash
set -euo pipefail

if [[ "$#" -ne 2 ]]; then
    echo "Need 2 arguments. Correct usage: ./cpu_alert.sh <json_file> <threshold>" 1>&2
    exit 2
fi

json_file="$1"
threshold="$2"

if [[ ! -s "$json_file" ]]; then
    echo "Error: File $json_file does not exist or is empty" 1>&2
    exit 2
fi

if [[ ! "$threshold" =~ ^[0-9]+$ ]]; then
    echo "Error: threshold is not a whole number" 1>&2
    exit 2
fi

if ! command -v jq >/dev/null 2>&1; then
    echo "Error: jq package not installed. Action: sudo apt install jq" 1>&2
    exit 2
fi

if ! results=$(jq -r --argjson  min_cpu "$threshold" '.servers[] | select(.state == "running" and .cpu >= $min_cpu) | [.name, .ip, .cpu] | @tsv' "$json_file"); then
    echo "Error: cannot parse '$json_file' as server json" 1>&2
    exit 2
fi

if [[ -z "$results" ]]; then
    exit 0
fi

alerts=0
while IFS=$'\t' read -r name ip cpu; do
    echo "ALERT: ${name} (${ip}) cpu=${cpu}%"
    alerts=$((alerts + 1))
done <<< "$results"

if (( alerts > 0)); then
    exit 1
fi
