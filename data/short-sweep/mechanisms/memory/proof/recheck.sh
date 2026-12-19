#!/bin/bash
# Usage under the research launcher: bash recheck.sh DECISIONS FRESH_SCRATCH
set -euo pipefail
test "$#" -eq 2
D=$(cd "$1" && pwd)
S=$(cd "$(dirname "$0")" && pwd)
mkdir "$2"
cd "$2"
unset LEAN_PATH
export LEAN_NUM_THREADS=2 PYTHONDONTWRITEBYTECODE=1
cp -R "$D/memory/base/." .
shasum -a 256 -c "$D/memory/checks/base.sha256" > base.log
cp -R "$D/memory/TurmiteLean/Highways/Memory" TurmiteLean/Highways/
cp "$D/memory/TurmiteLean/Highways/Memory.lean" TurmiteLean/Highways/
python3 -B "$S/boxes.py" "$D" . | tee boxes.log
cmp Envelopes.lean "$S/Envelopes.lean"
lean --version | tee version.log
grep -q 'version 4.34.1,' version.log
lake build TurmiteLean.Highways.Memory > build.log 2>&1
tail -1 build.log
export LEAN_PATH="$PWD/.lake/build/lib/lean:$PWD"
find TurmiteLean -name '*.lean' | LC_ALL=C sort | sed 's/\.lean$//;s:/:.:g' > modules.txt
for mod in Square Lookback Bounds Boxes Envelopes Results Cuts Boundary Pulse
do
  cp "$S/$mod.lean" .
  lean -o "$mod.olean" "$mod.lean"
  echo "$mod" >> modules.txt
done
cp "$S/Audit.lean" .
lean Audit.lean > audit.log 2>&1
python3 -B - <<'PY'
from pathlib import Path
import re
a=Path('audit.log').read_text()
rows=re.findall(r"'(.*)' depends on axioms: \[([^\]]*)\]", a)
plain=re.findall(r"'(.*)' does not depend on any axioms",a)
assert len(rows)+len(plain)==16, a
for name,values in rows:
    assert set(x.strip() for x in values.split(',')) <= {'propext','Classical.choice','Quot.sound'}, (name,values)
print("Axioms checked for",len(rows)+len(plain),"results")
PY
leanchecker --verbose $(cat modules.txt) > replay.log 2>&1
test "$(grep -c '^replaying ' replay.log)" -eq "$(wc -l < modules.txt)"
echo "Replayed $(wc -l < modules.txt | awk '{print $1}') modules"
