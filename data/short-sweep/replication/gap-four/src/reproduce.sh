#!/bin/bash
# Cold reproduction. Run from the packet root and use a fresh absolute output path.
set -euo pipefail
if [ "$#" -ne 1 ] || [[ "$1" != /* ]]; then echo 'reproduce.sh FRESH_ABSOLUTE_DIRECTORY' >&2; exit 2; fi
d=$1
mkdir "$d"
mkdir "$d"/{src,build,data,raw}
cp src/*.{py,cpp,sh} "$d/src"
cp data/{gap-four-phases.csv,controls.csv,n23.csv,atlas-coverage.csv,atlas-roster.csv,observation-engine.sha256} "$d/data"
origin=$PWD
cd "$d"
export PYTHONDONTWRITEBYTECODE=1
base=${ROOT:-/opt/homebrew}
for p in first cross large group literal centre audit passage continue; do
    "${CXX:-c++}" -std=c++17 -O3 -I"$base/include" -L"$base/lib" "src/$p.cpp" -o "build/$p" -lzstd -lz
done
mkdir raw/{early,late,centre}
w=LRRRLRRRRRRRRRR
for v in LRRRLRRRRRRRRR LRRRRRRRRRLRRR "$w" LRRRRRRRRRRLRRR; do
    build/first "$v" raw/early
done
build/large "$w" raw/early/"$w" 10000000000 3800 100000000
python3 src/freeze.py raw/early
cmp data/predictions.csv "$origin"/data/predictions.csv
cmp data/prediction-inputs.sha256 "$origin"/data/prediction-inputs.sha256
build/large "$w" raw/late/"$w" 100000000000 3800 100000000
build/cross raw/late 100000000000 LRRRLRRRRRRRRR 28 LRRRRRRRRRLRRR 83 LRRRRRRRRRRLRRR 37
for n in 22 24 23; do
    build/centre "$n" raw/centre/n"$n" 500000000000
done
bash src/second.sh raw build
python3 src/dispatch.py raw/census build 2
python3 src/panel.py raw build/audit
mkdir raw/passage
build/passage raw/passage
python3 src/landing.py raw build/continue
python3 src/derive.py raw tables
diff -qr tables "$origin"/tables
