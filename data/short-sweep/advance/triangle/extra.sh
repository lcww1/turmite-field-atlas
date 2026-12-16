#!/usr/bin/env bash
# Verify late samples in a build with the core Results module already checked.
set -euo pipefail
target=$(cd "$1" && pwd -P)
shift
cd "$(dirname "$0")"
cp Sweep.lean Markers.lean events.py audit.py history.csv budget.py family/*.lean "$target/"
cd "$target"
export PATH="$(lean --print-prefix)/bin:$PATH"
export PYTHONDONTWRITEBYTECODE=1
python3 -B events.py . "$@"
python3 -B budget.py .
python3 -Bu check.py Sweep Markers Samples Edges0 Edges1 Edges2 Edges3 Edges4 Edges5 \
    RecordLaw Snapshots Cap Nines Transfer PreparedArea PreparedBox Family Shared | tee queries-checked.csv
python3 -B audit.py | tee audit.log
python3 -B - <<'PY'
from pathlib import Path
import hashlib,csv
with open("checked.csv") as f:
    rows=list(csv.DictReader(f))
with open("queries-checked.csv") as f:
    rows.extend(csv.DictReader(f,fieldnames=["module","build_seconds","replay_seconds"]))
names={r["module"] for r in rows}
assert len(names)==len(rows) and names=={p.stem for p in Path(".").glob("*.lean")}
for name in names:
    assert f"replaying {name}" in Path(name+".log").read_text()
    assert Path(name+".olean").is_file()
for name,items in [("Family","finiteGrid identical joinClock far noPeriod areaExists threeTwentieths sideLengths rectangleAt boxExists halfFill solid"),
                   ("Nines","oldAtMostEight"), ("Shared","sharedFinite sharedPose sharedPath simultaneous")]:
    log=Path(name+".log").read_text()
    for item in items.split():
        assert "."+item+"' depends on axioms" in log
with open('all.sha256','w') as out:
    for file in sorted(Path(".").glob("*.lean")):
        digest=hashlib.sha256(file.read_bytes()).hexdigest()
        print(digest+'  '+file.name,file=out)
with open("verified.csv","w",newline="") as out:
    wr=csv.DictWriter(out,["module","build_seconds","replay_seconds"],lineterminator="\n")
    wr.writeheader()
    wr.writerows(rows)
print(len(names),'source modules compiled and independently replayed')
PY
