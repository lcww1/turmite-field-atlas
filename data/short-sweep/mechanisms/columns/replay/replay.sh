#!/bin/bash
# Supply decisions directory and a new, writable run directory.
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd -P)
base=$(cd "$1" && pwd -P)
mkdir "$2"
cd "$2"
mkdir raw streams
clang++ -std=c++20 -O3 -mcpu=native "$src/literal.cpp" -o literal
clang++ -std=c++20 -O3 -mcpu=native "$src/strip.cpp" -o strip
./strip >strip.csv
gzip -nc strip.csv >strip.csv.gz
python3 -B "$src/refresh.py" "$base" >refresh.log
./literal raw 135611 >times.csv 2>timing.log
gzip -nc times.csv >times.csv.gz
for f in raw/*.bin; do gzip -nc "$f" >"streams/$(basename "$f").gz"; done
python3 -B "$src/verify.py" "$base" . 135611 >verify.log
python3 -B "$src/contacts.py" "$base" . >contacts.log
python3 -B "$src/conflict.py" . >events.csv
python3 -B "$src/compare.py" . >partitions.csv
