#!/usr/bin/env bash
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1 LC_ALL=C
cd "$(dirname "$0")"
base=$PWD
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
cd "$temp"
for f in actual cost track; do
  "${CXX:-c++}" -std=c++17 -O3 "$base/work/$f.cpp" -o "$f"
done
for f in literal word patch initial; do zstd -qdc "$base/data/$f.zst" >"$f"; done
python3 "$base/work/epoch.py"
python3 "$base/work/study.py"
for f in schedule.json west.csv delayed.csv radii.csv entrances.csv; do cmp "$f" "$base/data/$f"; done
./actual | cmp - "$base/data/actual.log"
./track <expected | cmp - "$base/data/tracklog"
./cost initial <expected | cmp - "$base/data/costs"
python3 "$base/work/examples.py"
echo 'Local replays, schedules, arrival costs, views and independent Golly inputs agree.'
