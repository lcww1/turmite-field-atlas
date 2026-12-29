#!/usr/bin/env bash
# For little-endian Linux. The optional second argument is an existing
# set of even-billion snapshots. A fresh scratch directory is required.
set -euo pipefail
base=$(cd "$(dirname "$0")" && pwd)
export PYTHONDONTWRITEBYTECODE=1 LC_ALL=C
old=""
if [ "$#" -eq 2 ];then old=$(cd "$2" && pwd);fi
mkdir "$1"
cd "$1"
cp "$base/work/reference" .
checkz(){ zstd -dcq "$base/data/$1.zst" | cmp - "$2"; }
for name in clocks front shell bands contact view laps origin samples sixteen walls; do
 "${CXX:-c++}" -std=c++17 -O3 "$base/work/$name.cpp" -lzstd -o "x$name"
done
if [ -n "$old" ];then ln -s "$old" snap;else
 mkdir snap
 ./xclocks | cmp - reference
fi
for i in $(seq 0 2 98);do ./xfront "$i";done | ./xshell >runs 2>last
cmp checked "$base/data/strips.csv"
cmp last "$base/data/last"
awk -F, 'NR>1{print $3,$1,$2,$5;L[$1]=$2;C[$1]=$4;Y[$1]=$6}END{for(i=0;i<4;i++)print C[i],i,L[i]+1,Y[i]}' checked |sort -nk1,1 >marks
for i in $(seq 0 2 98);do ./xbands "$i";done >bands
checkz bands bands
cat depth?? >heights
checkz depth heights
awk -F, 'NR>1&&$7<4{print $3,$1,$2,$5,$7}' checked >watch
cat bands >>watch
(./xcontact 0 34; ./xcontact 34 68; ./xcontact 68 100) | sort -nk1 >contacts
checkz contacts contacts
./xview 0 100 >views
checkz views views
./xwalls >walls
checkz walls.tsv walls
./xsixteen >sixteen
checkz sixteen sixteen
./xlaps >word
checkz word word
./xsamples
for name in patch northA northB literal;do checkz "$name" "$name";done
python3 "$base/work/epoch.py"
./xorigin <expected >initial
checkz initial initial
bash "$base/check.sh"
