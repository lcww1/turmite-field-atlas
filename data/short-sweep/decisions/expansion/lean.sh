#!/bin/bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "Usage: bash lean.sh NEW_SCRATCH_DIRECTORY" >&2; exit 2; fi
here=$(cd "$(dirname "$0")" && pwd)
mkdir "$1"
cd "$1"
cp -R "$here/base/." .
cp "$here/lean/"*.lean .
unset LEAN_PATH
export LEAN_NUM_THREADS=1
lean --version | tee version.log
grep -q 'version 4.34.1,' version.log
lake build TurmiteLean.Highways.Memory.Common > build.log 2>&1
tail -1 build.log
export LEAN_PATH="$PWD/.lake/build/lib/lean:$PWD"
lean -j1 -o PrefixTransfer.olean PrefixTransfer.lean
lean -j1 Audit.lean > audit.log 2>&1
python3 -B - <<'PY'
from pathlib import Path
import re
t=Path('audit.log').read_text()
items=re.findall(r"'(.*?)' depends on axioms: \[([^\]]*)\]", t)
assert len(items)==7,items
for name,ax in items:
    assert set(a.strip() for a in ax.split(',')) <= {'propext','Quot.sound','Classical.choice'},(name,ax)
print('Axiom receipts checked for',len(items),'declarations')
PY
find TurmiteLean -name '*.lean' | LC_ALL=C sort | sed 's/\.lean$//;s:/:.:g' > modules.txt
echo PrefixTransfer >> modules.txt
leanchecker --verbose $(cat modules.txt) > kernel.log 2>&1
test "$(grep -c '^replaying ' kernel.log)" -eq "$(wc -l < modules.txt)"
echo "Rechecked $(grep -c '^replaying ' kernel.log) modules."
