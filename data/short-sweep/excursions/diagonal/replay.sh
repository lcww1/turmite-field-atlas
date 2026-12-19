#!/bin/sh
set -eu
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
python3 -B controls.py > "$work/controls"
cmp controls.txt "$work/controls"
"${CXX:-c++}" -std=c++17 -O3 strip.cpp -o "$work/strip"
"$work/strip" > "$work/steps.csv"
cmp steps.csv "$work/steps.csv"
echo 'Control certificates and all strip stage counts reproduced.'
