#!/usr/bin/env bash
# A fresh working directory is mandatory. Argument two can be an existing
# directory with the even-billion snapshots from field note 44.
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1 LC_ALL=C
root=$(cd "$(dirname "$0")" && pwd)
mkdir "$1"
if [[ -n "${2:-}" ]];then ln -s "$(cd "$2" && pwd)" "$1/snap";fi
cd "$1"
cp "$root/work/reference" .
for name in clocks race boundary touch direct; do
  "${CXX:-c++}" -O3 -std=c++17 "$root/work/$name.cpp" -lzstd -o "$name"
done
if [[ ! -d snap ]];then mkdir snap; ./clocks >fresh;cmp fresh reference;fi
python3 "$root/work/cohort.py"
python3 "$root/work/postplan.py"
for name in race boundary touch direct; do
  for j in $(seq 0 2 98); do "./$name" "$j"; done >"$name.txt"
done
python3 "$root/work/filter.py" <touch.txt >contacts
match() { zstd -qdc "$root/data/$1.zst" | cmp - "$2"; }
match ledger race.txt
match contacts contacts
match breaches boundary.txt
match directlog direct.txt
cp "$root/competition.csv" .
for pair in "after later" "back before"; do
  read -r script target <<< "$pair"
  segments=$(python3 "$root/work/$script.py" --plan)
  for j in $segments; do ./boundary "$j"; done > "$target"
  match "$target" "$target"
done
bash "$root/check.sh"
