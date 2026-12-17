#!/bin/bash
# Run from an extracted copy, with tables in data/ and a fresh work/.
# Argument 1 is the earlier field study data/short-sweep/advance/joint.
set -euo pipefail
earlier="$1"
test -e "$earlier"/output/start.bin.gz
mkdir -p work
for name in start anchor
do
  gzip -dc "$earlier/output/$name.bin.gz" > "work/$name.bin"
done
gzip -dc "$earlier/later/output/anchor.bin.gz" > work/join.bin

for name in shells audit raw
do
  clang++ -std=c++17 -O3 -mcpu=native "source/$name.cpp" -o "work/$name"
done

work/shells < work/join.bin > work/shells.csv 2> work/shells.log
work/audit work/audit 250000000000 < work/start.bin 2> work/audit.log
work/raw work/raw 250000000000 2> work/raw.log
python3 -B source/validate.py "$earlier"
for table in audit.csv audit-state.txt raw.csv raw-state.txt
do
  cmp "work/$table" "data/$table"
done
for table in fresh.csv profiles.csv
do
  cmp "work/$table" <(gzip -dc "data/$table.gz")
done
cmp work/raw-final.bin <(gzip -dc data/final.bin.gz)
python3 -B source/summary.py "$earlier" work > work/outcomes.txt
for table in exceptions.csv radial.csv worst.csv failures.csv milestones.csv costs.csv bands.csv
do
  cmp "work/$table" "data/$table"
done
cmp work/outcomes.txt checks/outcomes.txt

