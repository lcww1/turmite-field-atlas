#!/usr/bin/env bash
# Serial from blank by default. Give an existing note 44 snapshot directory
# as a second argument to reuse its even-billion checkpoints.
set -euo pipefail
export LC_ALL=C PYTHONDONTWRITEBYTECODE=1
base=$(cd "$(dirname "$0")" && pwd)
mkdir "$1"
out=$(cd "$1" && pwd)
if [[ -n "${2:-}" ]]; then ln -s "$(cd "$2" && pwd)" "$out/snap"; fi
cd "$out"
cp "$base/work/reference" .
for name in blocks supply watch late extended impact clocks; do
  "${CXX:-c++}" -O3 -std=c++17 "$base/work/$name.cpp" -lzstd -o "$name"
done
if [[ ! -d snap ]]; then mkdir snap; ./clocks > fresh; cmp fresh reference; fi
mkdir parts trials seg more
for j in $(seq 0 2 98); do
  ./blocks "$j" > "parts/$(printf '%02d' "$j")"
done
cat parts/* > blocks.tsv
python3 "$base/work/join.py" > words
for j in $(seq 0 2 98); do
  ./supply "$j" > "seg/$(printf '%02d' "$j")"
  ./watch "$j" > "trials/$(printf '%02d' "$j")"
done
cat seg/* >stream
cat trials/* > watch.tsv
python3 "$base/work/pending.py"
for j in $(seq 2 2 98); do
  ./late "$j" > "more/$(printf '%02d' "$j")"
done
awk '!seen[$2]++' more/* >late.tsv
same() { zstd -qdc "$base/data/$1.zst" | cmp - "$1"; }
for name in turns words watch.tsv late.tsv; do same "$name"; done
# Lists depend on the verified tables and note 44/45 record data.
python3 "$base/audit.py" --lists .
for j in $(seq 0 2 98); do ./extended "$j"; done >sweep
awk '{print 2*int($1/2000000000)}' targets | sort -nu | while read -r j; do ./impact "$j"; done >landings
awk '$1=="S"{print $2,$4,$5}' stream >strips
awk '$1=="S"{print $2,substr($3,421)}' stream >history
same history
for name in strips sweep landings; do same "$name"; done
bash "$base/check.sh"
