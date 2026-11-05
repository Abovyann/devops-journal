#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
    echo "Must give 2 variables: source and destination" >&2
    exit 1
fi

source="$1"
dest="$2"

if [[ ! -d "$source" ]]; then
    echo "Directory does not exist." >&2
    exit 1
fi

mkdir -p "$dest"
timestamp=$(date +"%Y%m%d_%H%M%S")
src_name=$(basename "$source")
archive_file="${dest}-${src_name}_${timestamp}.tar.gz"

tar -czf "$archive_file" "$source"
ls -lh "$archive_file"