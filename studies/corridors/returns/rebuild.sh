#!/usr/bin/env bash
# Point to the directory produced by note 44's rebuild.sh. Its snap
# directory contains the even-billion checkpoints, or is a link to them.
set -euo pipefail
base=$(cd "$(dirname "$0")" && pwd)
snap=$(cd "$1/snap" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
export LC_ALL=C
ln -s "$snap" snap
cp "$base/../work/reference" .
for name in cuts supply trace; do
  "${CXX:-c++}" -O3 -std=c++17 -I"$base/../work" "$base/work/$name.cpp" -lzstd -o "$name"
done
for name in views sixteen; do zstd -qdc "$base/../data/$name.zst" >"$name";done
check_one() { zstd -qdc "$base/data/$1.zst" | cmp - "$1"; }
for j in 0 12 24 28 40 52 64 76 88; do
  end=$((j+12))
  if [ "$j" = 24 ]; then end=28;fi
  ./cuts 7 "$j" "$end" <views
done |sort -nk1 >cuts7
./cuts 16 0 11 <sixteen | sort -nk1 >cuts16
check_one cuts7
check_one cuts16
./supply
./trace
for name in diagonal incoming impact passages preparation;do check_one "$name";done
python3 -B "$base/verify.py" |cmp - "$base/receipt"
