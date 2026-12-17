#!/bin/bash
# Run from the study root with a fresh directory as sole argument.
# These are literal blank replays through the final recorded endpoint.
set -euo pipefail
test "$#" -eq 1
mkdir "$1"
dst=$(cd "$1" && pwd -P)
src=$(cd "$(dirname "$0")" && pwd -P)
cd "$src"
mkdir -p "$dst/output" "$dst/prior/output"
cp prior/entries.csv.gz "$dst/prior/output/"
for app in blank edge monitor scale ring packed;do
  clang++ -std=c++17 -O3 -Wall -Wextra "source/$app.cpp" -o "$dst/$app"
done
"$dst/blank" control >"$dst/blank20.csv" 2>"$dst/control.log"
"$dst/edge" 20 4000 "$dst/edge20"
"$dst/blank" >"$dst/blank19.csv"
"$dst/edge" 19 60000 "$dst/edge19"
cmp "$dst/blank19.csv" "$dst/edge19.csv"
cmp "$dst/blank20.csv" "$dst/edge20.csv"
python3 -B source/patterns.py "$dst/edge19" "$dst/output/pattern.json"
python3 -B source/gates.py "$dst/edge19" "$dst/output/gates.json"
cmp output/pattern.json "$dst/output/pattern.json"
cmp output/gates.json "$dst/output/gates.json"
python3 -B source/encode.py "$dst/output/gates.json" <"$dst/output/pattern.json" >"$dst/pattern.txt"
"$dst/monitor" "$dst/edge19.csv" <"$dst/pattern.txt" >"$dst/monitor.csv"
python3 -B source/score.py "$dst" "$dst/prior" "$dst/output" all
python3 -B source/control.py control/*.json "$dst/output/edge20.bin.gz"
python3 -B control/verify_poly.py control/*.json >"$dst/poly.csv"
cmp control/prior.csv "$dst/poly.csv"
python3 -B source/exterior.py "$dst/output/gates.json" >"$dst/output/exterior.log"
python3 -B source/predict.py "$dst/output/edge19-stats.csv.gz" >"$dst/output/forecast.csv"
"$dst/scale" >"$dst/scale.csv"
python3 -B source/scale_check.py "$dst" "$dst/output"
python3 -B source/next.py "$dst/output"
"$dst/ring" >"$dst/ring.csv"
python3 -B source/profiles.py "$dst" "$dst/output"
python3 -B source/encode_gates.py <"$dst/output/gates.json" >"$dst/gates.txt"
"$dst/packed" 116105 <"$dst/gates.txt" >"$dst/packed.csv"
python3 -B source/halves.py "$dst/output"
python3 -B source/test15.py "$dst" "$dst/output"
python3 -B source/resetpath.py "$dst/output" >"$dst/output/resetpath.txt"
python3 -B source/resetcheck.py "$dst/output"
python3 -B source/independent.py "$dst/output"
python3 -B - "$dst/output" <<'PY'
import gzip,sys
from pathlib import Path
for p in Path(sys.argv[1]).iterdir():
    q=Path('output')/p.name
    read=lambda f: gzip.decompress(f.read_bytes()) if f.suffix=='.gz' else f.read_bytes()
    assert read(p)==read(q),p
print('Physical replays and derived tables agree with the archive.')
PY
