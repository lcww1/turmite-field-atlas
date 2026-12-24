#!/bin/sh
# Execute from the parent of an extracted report. Use a fresh directory for --full.
set -eu
export PYTHONDONTWRITEBYTECODE=1
export PYTHONPATH="$PWD/report/code:$PWD/report/witness"
py=${PYTHON:-python3}
(cd report && shasum -a 256 -c SHA256SUMS >/dev/null)
(cd report/resume && shasum -a 256 -c state.sha256)
(cd report/input && shasum -a 256 -c SHA256SUMS >/dev/null)
(cd report/raw && shasum -a 256 -c complete.sha256 >/dev/null)
cmp report/input/SHA256SUMS report/raw/input.sha256
for p in feeding balance pairs delayed natural strips spacing gap_replay marker local_replay splice centre_controls lift return_marker relay centre_hit;do "$py" "report/witness/$p.py";done
"$py" report/code/view.py --verify
"$py" report/code/mapcheck.py
"$py" report/code/weight.py
echo 'Checksums, short replays and table generation passed.'
case "${1:-}" in
  '') exit 0;;
  --lean) exec sh report/lean/check.sh;;
  --full) ;;
  *) echo 'Use --lean for the compiler and kernel or --full for the physical replays.';exit 2;;
esac
mkdir -p work
mkdir work/reproduction
cp -R report work/reproduction/report
cd work/reproduction
export PYTHONPATH="$PWD/report/code:$PWD/report/witness"
mkdir -p work/run
for name in csv bin focus outer links events;do cp report/raw/walk.$name work/run/;done
for f in home_index halves capture inlets follow localdigits streaks backruns extract window;do
  case "$f" in
    home_index|halves|extract|window) out=$f;;
    *) out=$f-run;;
  esac
  "${CXX:-c++}" -std=c++20 -O3 report/code/$f.cpp -o work/$out
done
"${CXX:-c++}" -std=c++20 -O3 report/witness/slots.cpp -o work/slots
"${CXX:-c++}" -std=c++20 -O3 report/witness/delay.cpp -o work/delay
(cd report/witness && ../../work/delay)
work/slots > work/slots.csv
cmp work/slots.csv report/witness/slots.csv
for f in home_index contacts halves capture inlets follow localdigits streaks backruns continuous sequence cadence aftersix seventh height longruns conditional live audit horizon discount next frontier candidates ports gaps windows switchboards view;do
  "$py" "report/code/$f.py"
done
(cd report && shasum -a 256 -c SHA256SUMS >/dev/null)
echo 'Independent physical replay and regenerated file checks passed.'
