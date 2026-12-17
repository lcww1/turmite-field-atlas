#!/bin/bash
# Supply a new directory on the research disk. Use --search for recovery too.
set -euo pipefail
[ "$#" -ge 1 ] && [ "$#" -le 2 ]
here=$(cd "$(dirname "$0")" && pwd)
mkdir "$1"
scratch=$(cd "$1" && pwd)
cd "$here"
if test -f SHA256SUMS; then shasum -a 256 -c SHA256SUMS > "$scratch/hashes.log"; fi
shasum -a 256 -c output/extension.sha256
cp -R source inputs "$scratch/"
cd "$scratch"
export PYTHONDONTWRITEBYTECODE=1
export CLANG_MODULE_CACHE_PATH="$PWD/work/cache"
mkdir -p output/{polygons,wide,edges,new} work/{sides,poly2} checks
python3 -B -c 'import sys;assert sys.version_info >= (3,10)'
for unit in tiles edges holdout; do
    c++ -std=c++17 -O3 -Wall -Wextra "source/$unit.cpp" -o "work/$unit"
done
wide=LLRLRRLLLRLLLLLLRLRLL
guard=LLRLRRLLLRLLLLLLRLRRR
if [ "$#" -eq 2 ] && [ "$2" = --search ]; then
    c++ -std=c++17 -O3 -Wall -Wextra source/extract.cpp -o work/extract
    for group in guards short regular; do
        while read -r word heading limit; do
            work/extract "$word" "$heading" "$limit"
        done < "inputs/$group.txt"
    done
    python3 -B source/late.py inputs/guards.txt > work/guard.log
    python3 -B source/other2.py inputs/short.txt > work/short.log
    python3 -B source/large.py inputs/regular.txt > work/regular.log
    python3 -B source/tiled.py make "work/poly2/$wide.json" > work/wide.log
    mkdir work/standard
    for f in work/poly2/*.json; do
        if [ "$f" != "work/poly2/$wide.json" ]; then cp "$f" work/standard/; fi
    done
    python3 -B source/polygon.py work/standard/*.json > work/standard.log
    diff -r output/polygons "$here/output/polygons"
    diff -r output/wide "$here/output/wide"
else
    cp "$here"/output/polygons/*.json output/polygons/
    cp "$here"/output/wide/*.json output/wide/
fi
python3 -B source/verify_poly.py output/polygons/*.json > output/verified36.csv
python3 -B source/tiled.py work/tiles "output/polygons/$guard.json" "output/wide/$wide.json" > output/tileres.csv 2>checks/strips.txt
python3 -B source/check.py > output/poses.csv
python3 -B source/report.py > output/summary.log
for args in 'LLRLRRLLLRLLLLLLLLLRL 1 4700' 'LLRLRRLLLRLLLLRRLLLRR 0 3400'; do
    read -r w h end <<< "$args"
    work/edges "$w" > "output/edges/$w.csv"
    work/holdout "$w" "$h" "$end" > "output/new/$w.csv"
done
python3 -B source/fit.py >output/fit.log
python3 -B source/validate_edges.py >output/edge-check.log
python3 -B source/extrema.py >output/extrema.log
for f in checks/strips.txt output/{verified36,tileres,verified,poses,projected,laws,box,next}.csv output/{summary,edge-check,fit,extrema}.log output/{edges,new}/*.csv; do
    cmp "$f" "$here/$f"
done
cat output/summary.log
echo 'Integer checks, frozen poses and short edge diagnostics agree.'
