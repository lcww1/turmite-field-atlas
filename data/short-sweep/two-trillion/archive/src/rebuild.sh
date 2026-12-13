#!/bin/bash
set -eu -o pipefail
: "${HIGHWAY:?Highway Atlas checkout}" "${TIM:?McNamara checkout}" "${MAPS:?map directory}"
input=$(cd "$(dirname "$0")/.." && pwd)
if [ -e "$1" ];then echo 'Choose a fresh scratch directory';exit 1;fi
mkdir -p "$1"
cd "$1"
out=$PWD
export PYTHONDONTWRITEBYTECODE=1
cp -R "$input/src" .
mkdir work data
cc -O3 src/eligible.c -o work/eligible
for f in replay shape_replay;do
  c++ -O3 -std=c++17 "$HIGHWAY/tools/$f.cpp" -o "work/$f"
done
cp -R "$input/periods" .
python3 src/check.py "$MAPS" "$HIGHWAY" "$TIM"
python3 src/extend.py "$HIGHWAY"
for part in panel2 panel3 depth1;do
    mkdir -p "$part/data"
    cp -R "$input/$part/periods" "$part/"
    python3 src/recheck.py "$MAPS" "$HIGHWAY" "$TIM" "$out/$part"
    if test -f "$input/$part/data/related.csv"; then python3 src/related.py "$out/$part" "$HIGHWAY"; fi
done
python3 src/eligible_orders.py "$MAPS"
python3 src/requirements.py --write
python3 src/summary.py --save
python3 src/local.py
diff -u "$input/summary.csv" "$out/summary.csv"
