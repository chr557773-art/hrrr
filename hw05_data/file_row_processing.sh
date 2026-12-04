#!/usr/bin/env bash

# Stop immediately if any command fails. Treat unset variables and pipeline
# failures as errors as well.
set -euo pipefail

input_text="mobydick.txt"
rows_file="rows.txt"
output_file="post_processing_file.txt"

if [[ ! -r "$input_text" ]]; then
    echo "Error: cannot read $input_text" >&2
    exit 1
fi

if [[ ! -r "$rows_file" ]]; then
    echo "Error: cannot read $rows_file" >&2
    exit 1
fi

total_lines=$(wc -l < "$input_text")
processed_count=0

# Overwrite the output file at the beginning of each run.
: > "$output_file"

while IFS= read -r raw_line_number || [[ -n "$raw_line_number" ]]; do
    # Remove spaces and Windows carriage-return characters.
    line_number=$(printf '%s' "$raw_line_number" | tr -d '[:space:]')

    # Ignore blank lines in rows.txt.
    if [[ -z "$line_number" ]]; then
        continue
    fi

    if [[ ! "$line_number" =~ ^[1-9][0-9]*$ ]]; then
        echo "Error: invalid line number: $line_number" >&2
        exit 1
    fi

    if (( line_number > total_lines )); then
        echo "Error: line $line_number is beyond the end of $input_text" >&2
        exit 1
    fi

    extracted_line=$(sed -n "${line_number}p" "$input_text")

    printf '%s\n' "$extracted_line"
    printf '%s\n' "$extracted_line" >> "$output_file"

    processed_count=$((processed_count + 1))
done < "$rows_file"

echo "Processed lines: $processed_count"
