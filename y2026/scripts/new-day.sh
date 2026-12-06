#!/usr/bin/env bash
# Usage: scripts/new-day.sh <day>
# Creates src/dayNN.gleam from the template and data/NN/, and downloads the
# puzzle input when AOC_SESSION is set to your adventofcode.com session cookie.
set -euo pipefail
cd "$(dirname "$0")/.."

day_num=$((10#${1:?Usage: scripts/new-day.sh <day>}))
day=$(printf '%02d' "$day_num")

mkdir -p "data/$day"
touch "data/$day/test_input.txt"
[ -e "src/day$day.gleam" ] || cp src/template.gleam "src/day$day.gleam"

if [ -n "${AOC_SESSION:-}" ]; then
  curl -fsS \
    -A "github.com/blevinstein/adventofcode new-day script" \
    -H "Cookie: session=$AOC_SESSION" \
    -o "data/$day/input.txt" \
    "https://adventofcode.com/2026/day/$day_num/input"
else
  echo "AOC_SESSION is not set; skipping input download" >&2
fi
