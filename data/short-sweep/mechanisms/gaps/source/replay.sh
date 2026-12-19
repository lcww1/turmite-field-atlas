#!/bin/bash
# Run in fresh scratch, with the two input roots passed as absolute paths.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
decisions=$1
lean=$2
mkdir partA partB partC partD partE fold1 records
for source in scan fold;do
  clang++ -std=c++17 -O3 -Wall -Wextra -Werror "$here/source/$source.cpp" -o "$source"
done
cp "$here/data/open.bin.gz" records/
gzip -dc records/open.bin.gz > open.bin
(cd partA && ../scan ../open.bin 10346308 250000000000 2>log)
gzip -dc "$decisions"/gaps/data/final.bin.gz | cmp - partA/time250000000000.bin
(cd partB && ../scan ../partA/area10346308.bin 10877627 2>log)
(cd partC && ../scan ../partB/area10877627.bin 14500000 300000000000 350000000000 2>log)
(cd fold1 && ../fold ../partC/area11500000.bin 16777215 2>log)
(cd partD && ../scan ../fold1/area14500000.bin 16000000 2>log)
(cd partE && ../scan ../fold1/area16000000.bin 16777215 2>log)
python3 -B "$here/source/overlap.py" "$PWD" "$lean" records > overlap.log
python3 -B "$here/source/assemble.py" "$PWD" records > assemble.log
python3 -B "$here/source/score.py" "$decisions" records records > score.log
for f in overlap.csv anchors.csv long.csv bands.csv parts.csv exceptions.csv;do
  cmp "$here/data/$f" "records/$f"
done
for f in overlap.log assemble.log score.log;do
  cmp "$here/checks/$f" "$f"
done
gzip -dc "$here/data/final.bin.gz" | cmp - partE/area16777215.bin
