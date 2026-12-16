#!/usr/bin/env bash
# Usage: bash build.sh NEW_DIRECTORY [workers]
set -euo pipefail
if [[ $# -lt 1 || $# -gt 2 ]]; then
    echo 'Choose an unused output path and optionally a worker count.' >&2
    exit 2
fi
mkdir "$1"
out=$(cd "$1" && pwd -P)
cd "$(dirname "$0")"
export LEAN_NUM_THREADS=1 TRI_WORKERS="${2:-1}" PYTHONDONTWRITEBYTECODE=1
src=$PWD
cp lean-toolchain check.py propose.py "$out/"
for file in ./*.lean; do
    case "$file" in
        ./Sweep.lean|./Markers.lean) ;;
        *) cp "$file" "$out/" ;;
    esac
done
cd "$out"
export PATH="$(lean --print-prefix)/bin:$PATH"
lean --version | tee version.txt
grep -F 'version 4.34.1,' version.txt >/dev/null
python3 -B propose.py .
echo 'module,build_seconds,replay_seconds' > checked.csv
python3 -Bu check.py StripGeometry StretchGeometry Motion Volume Replay HexData \
    VisitReduction BlockClock Geometry Transport Seams Closure Finite Growth \
    Timing Shape Bounds Fill prefix Entrance States Midpoints \
    Lane0 Lane1 Lane2 Lane3 Lane4 Lane5 Columns closure Comparison Results \
    | tee -a checked.csv
cat Results.log
python3 -B - <<'PY'
from pathlib import Path
import hashlib,csv
with open("checked.csv") as f:
    rows=list(csv.DictReader(f))
names={r["module"] for r in rows}
assert len(names)==len(rows) and names=={p.stem for p in Path(".").glob("*.lean")}
for name in names:
    assert f"replaying {name}" in Path(name+".log").read_text()
    assert Path(name+".olean").is_file()
with open('proofs.sha256','w') as out:
    for file in sorted(Path(".").glob("*.lean")):
        digest=hashlib.sha256(file.read_bytes()).hexdigest()
        print(digest+'  '+file.name,file=out)
print(len(names),'source modules compiled and independently replayed')
PY
bash "$src/extra.sh" "$out"
