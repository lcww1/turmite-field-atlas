#!/bin/bash
# Use a new scratch destination. Sources and checked receipts stay read-only.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
if [ "$#" -ne 1 ]; then
    echo "Usage: bash replay.sh NEW_SCRATCH_DIRECTORY" >&2
    exit 2
fi
mkdir "$1"
dest=$(cd "$1" && pwd)
cd "$here"
if test -f SHA256SUMS; then shasum -a 256 -c SHA256SUMS > "$dest/manifest.log"; fi
cp -R base/. "$dest/"
cd "$dest"
shasum -a 256 -c "$here/checks/base.sha256" > base.log
mkdir -p TurmiteLean/Highways
cp -R "$here/TurmiteLean/Highways/Memory" TurmiteLean/Highways/
cp "$here/TurmiteLean/Highways/Memory.lean" TurmiteLean/Highways/
cp "$here/Run.lean" "$here/Audit.lean" .
unset LEAN_PATH
export LEAN_NUM_THREADS=2
lean --version | tee version.log
grep -q 'version 4.34.1,' version.log
lake build TurmiteLean.Highways.Memory > build.log 2>&1
tail -1 build.log
lake env lean Audit.lean > audit.log 2>&1
python3 -B - <<'PY'
from pathlib import Path
import re
t=Path('audit.log').read_text()
rows=re.findall(r"'(.*)' depends on axioms: \[([^\]]*)\]", t)
assert len(rows)==21,rows
for theorem,ax in rows:
    assert set(a.strip() for a in ax.split(',')) <= {'propext','Classical.choice','Quot.sound'},(theorem,ax)
print('Checked axiom lists for',len(rows),'theorems')
PY
# Include every baseline .lean dependency and the new modules.
find TurmiteLean -name '*.lean' | LC_ALL=C sort | sed 's/\.lean$//;s:/:.:g' > modules.txt
lake env leanchecker --verbose $(cat modules.txt) > replay.log 2>&1
test "$(grep -c '^replaying ' replay.log)" -eq "$(wc -l < modules.txt)"
echo "Rechecked $(grep -c '^replaying ' replay.log) modules."
lake env lean --run Run.lean "$here/data/periods.txt" > thresholds.csv
cmp thresholds.csv "$here/data/thresholds.csv"
python3 -B "$here/verify.py" "$here/data" | tee unfold.log
echo "Build, kernel replay, executable thresholds and independent unfolding passed."
