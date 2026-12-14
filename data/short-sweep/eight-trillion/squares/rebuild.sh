#!/usr/bin/env bash
# Fresh external output directory. The source bundle is read only.
set -euo pipefail
root=$(cd "$(dirname "$0")" && pwd)
mkdir "$1"
out=$(cd "$1" && pwd)
mode=${2:-quick}
case "$mode" in
  quick|full|panel|literal) ;;
  *) echo 'Choose quick, full, panel or literal.' >&2; exit 1 ;;
esac
export PYTHONDONTWRITEBYTECODE=1
cd "$root"
python3 affine/search.py "$out/schedule.json"
cmp "$out/schedule.json" affine/schedule.json
python3 affine/check.py "$out/small.csv"
cmp "$out/small.csv" affine/small.csv
python3 affine/audit.py
python3 plateau.py "$out"
cmp "$out/plateau.csv" data/plateau.csv
python3 half.py >"$out/six.log"
cmp "$out/six.log" data/six.log
python3 budget.py
if [ "$mode" = quick ]; then
    python3 verify.py "$out"
else
    c++ -O3 -std=c++17 trace.cpp -o "$out/trace"
    c++ -O3 -std=c++17 jump.cpp -o "$out/jump"
    python3 verify.py "$out" --replay
    python3 affine/stress.py "$out" "$out/stress.csv"
    cmp "$out/stress.csv" affine/stress.csv
fi
if [ "$mode" = panel ] || [ "$mode" = literal ]; then
    python3 catalogue.py "$out/replay" "$out"
fi
if [ "$mode" = literal ]; then
    python3 catalogue.py "$out/literal" "$out" --literal
fi
echo "All $mode checks passed."
