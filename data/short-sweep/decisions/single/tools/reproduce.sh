#!/bin/bash
# Use an empty scratch directory or a disposable parent checkout as described in the guide.
set -eu
test -d "$SINGLE"
export LEAN_NUM_THREADS=1
case "$1" in
literal)
    c++ -std=c++17 -O3 "$SINGLE/tools/literal.cpp" -o literal
    mkdir -p tools evidence
    cp "$SINGLE/tools/"{remaining-low,entrances}.csv tools/
    python3 -B "$SINGLE/tools/literal.py" ./literal
    diff -r evidence/paths "$SINGLE/evidence/paths"
    ;;
dense)
    mkdir -p work/dense
    c++ -std=c++17 -O3 "$SINGLE/tools/finite.cpp" -o work/dense/finite
    work/dense/finite work/dense 23 1368 3236 942338304 940769280
    mv work/dense/1.txt work/dense/957.txt
    shasum -a 256 -c "$SINGLE/evidence/dense.sha256"
    for b in 16384 32768;do
        src="$SINGLE/lean/TurmiteLean/Highways/SingleRight/Dense$b.lean"
        cp "$src" Dense$b.lean
        lake env lean -j1 -o Dense$b.olean Dense$b.lean
        lake env bash -c 'export LEAN_PATH="$PWD:$LEAN_PATH";leanchecker --verbose "$1"' _ Dense$b
    done
    ;;
chain)
    shift
    test -f TurmiteLean/Highways/SingleRight/Ledger.lean
    test ! -e result
    test ! -e work
    mkdir -p result/tools result/lean/TurmiteLean/Highways/SingleRight work/logs work/objects
    cp -R "$SINGLE"/tools/. result/tools/
    cp "$SINGLE/lean/TurmiteLean/Highways/SingleRight/Grouping.lean" result/lean/TurmiteLean/Highways/SingleRight/
    cp TurmiteLean/Highways/SingleRight/Ledger.lean work/
    c++ -std=c++17 -O3 result/tools/finite.cpp -o work/propose
    echo 2 >work/cap
    python3 -B - <<'PY'
from pathlib import Path
base=Path('.lake/build/lib/lean')
for f in base.rglob('*.olean'):
    if f.name=='Grouping.olean':continue
    t=Path('work/objects')/f.relative_to(base)
    t.parent.mkdir(parents=True,exist_ok=True)
    t.symlink_to(f.resolve())
PY
    python3 -B -c 'import sys;sys.path.insert(0,"result/tools");from build import check;check("Grouping")'
    mkdir -p result/evidence
    for n in "$@"
    do
        python3 -Bu result/tools/chain.py "$n"
        if [ "$1" = 61 ]; then
            python3 -B result/tools/advance.py "$n"
        fi
    done
    ;;
*) echo 'modes: literal, dense, chain 61 [38 55 48 42]' >&2;exit 1;;
esac
