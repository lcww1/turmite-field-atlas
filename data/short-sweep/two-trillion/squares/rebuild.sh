#!/usr/bin/env bash
# Recheck a fresh extracted copy of this study. All generated files stay
# in the caller's new working directory. No private input is required.
set -eu -o pipefail
here=$(cd "$(dirname "$0")" && pwd)
if [ -e "$1" ]; then echo "Please choose a fresh output directory"; exit 1; fi
mkdir "$1"
cd "$1"
export PYTHONDONTWRITEBYTECODE=1
for file in certify record probes; do
  c++ -std=c++17 -O3 "$here/$file.cpp" -o "$file"
done
gzip -dc "$here/checkpoint.rim.gz" > checkpoint.rim
gzip -dc "$here/early-18749.rim.gz" > early-18749.rim
gzip -dc "$here/proof8.bin.gz" > proof8.bin
./record 64
cmp moves.csv "$here/moves.csv"
cmp laps.csv "$here/laps.csv"
./probes -18749
./certify 6 -18749 2 0 0 3500 -2400
./certify 6
./certify 8
./certify 11 4
for test in '6 -18749 1 0 0 3500 -2400' '6 0 1' '6 -18749 2 0 0 0 0' '6 -18749 2 0 0 3500 -2400 2' '8 0 0' '11 4 0 0 0 0'; do
  if ./certify $test; then echo "Unexpected success on the control $test"; exit 1; fi
done
python3 "$here/check6.py" > queries.csv
cmp queries.csv "$here/queries.csv"
python3 "$here/verify.py" --native-probes
if [ "${2:-}" = '--blank' ]; then
  mkdir independent; cd independent
  c++ -std=c++17 -O3 "$here/entrance.cpp" -o entrance
  ./entrance
  cmp early-18749.rim ../early-18749.rim
  python3 "$here/traceback.py" preceding.csv
  cmp backward-control.csv "$here/backward-control.csv"
  c++ -std=c++17 -O3 "$here/blank.cpp" -o blank
  printf '14997281622\n15003505252\n' | ./blank LRRRRLLR
  cmp eight.bin ../proof8.bin
fi
