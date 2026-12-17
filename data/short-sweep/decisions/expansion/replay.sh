#!/bin/bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "Usage: bash replay.sh NEW_SCRATCH_DIRECTORY" >&2; exit 2; fi
here=$(cd "$(dirname "$0")" && pwd)
mkdir "$1"
cd "$1"
scratch=$PWD
if test -f "$here/SHA256SUMS"; then
    (cd "$here";shasum -a 256 -c SHA256SUMS) > manifest.log
fi
cp -R "$here/source" "$here/inputs" .
mkdir output checks seeds reduced fork_seeds
python3 -B source/analysis.py > checks/analysis.log
python3 -B source/breaks.py > checks/controls.log
python3 -B source/validate.py > checks/golly.csv
echo 'Verified visit bounds, sharpness controls and eight prepared starts'
python3 -B source/shrink.py
python3 -B source/recheck.py > checks/reduced.csv
echo 'Verified reverse searches and reduced starts'
python3 -B source/forks.py > checks/forks.log
python3 -B source/waves.py > checks/waves.log
python3 -B source/laws.py > checks/laws.log
python3 -B source/twin.py > checks/twin.csv
python3 -B source/common.py
echo 'Verified the supplement, sector integrals and paired starts'
export CLANG_MODULE_CACHE_PATH="$scratch/modules"
c++ -std=c++17 -O2 source/finite.cpp -o finite
python3 -B source/finite.py "$scratch/finite"
for dir in output seeds reduced fork_seeds; do diff -rq "$dir" "$here/$dir"; done
for f in checks/*; do cmp "$f" "$here/$f"; done
echo 'All numerical tables, seeds and comparison logs reproduced'
bash "$here/lean.sh" "$scratch/lean-proof"
cmp "$scratch/lean-proof/audit.log" "$here/checks/audit.log"
echo 'Lean audit reproduced'
