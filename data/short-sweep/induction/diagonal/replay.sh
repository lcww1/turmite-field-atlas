#!/bin/sh
set -eu
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
python3 -B band.py > "$work/band"
cmp band-check.txt "$work/band"
"${CXX:-c++}" -O3 -std=c++17 chronology.cpp -o "$work/check"
"$work/check" > "$work/layers.csv"
cmp layers.csv "$work/layers.csv"
echo 'Band certificate and all crossing tests reproduced.'
