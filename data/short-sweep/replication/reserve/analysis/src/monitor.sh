#!/bin/bash
# Run through turmite-job from the research directory. The simulation owns runs/.
# Monitor reads only sealed 4T and 8T records.
set -euo pipefail
cd "$D"
export VECLIB_MAXIMUM_THREADS=1 OPENBLAS_NUM_THREADS=1
for h in 4 8; do
    if ((h==4)); then event=work/4T_audited.txt; folder=analysis/interim; else event=runs/finished.utc; folder=analysis/tables; fi
    while [[ ! -e "$event" ]]; do
        sleep 60
    done
    if [[ -f work/verified$h ]]; then continue; fi
    echo "Auditing $h trillion" "$(date -u)"
    python - "$h" <<'PY'
import csv,sys
from pathlib import Path
h=int(sys.argv[1])
at=Path('analysis/at4')
at.mkdir(exist_ok=True)
bad=[]
for row in csv.DictReader(open('freeze/predictions.csv')):
    w=row["rule"]
    receipt=sorted(Path("runs/blocks").glob(w+"-*.txt"))
    rec=[p for p in receipt if int(p.stem.split('-')[1])<=h*5]
    state=rec[-1].read_text().split()
    if w=='LRRLRLLR':
        assert len(rec)==9 and state[:2]==['verified_highway','3623952824064']
        continue
    if h==8 and w=="LRLRLRRL":
        assert state[:3]==["cell_guard","7967981613824","2000000030"]
        assert len(rec)==30 and Path("analysis/guard/guard.audit").exists()
        assert (at/(w+".samples")).read_text().splitlines()==Path('runs/records',w+'.samples').read_text().splitlines()[:91]
        continue
    if len(rec)!=h*5-10 or state[0]!=('halfway' if h==4 else 'complete'):
        bad.append((w,state[0],state[1]))
        continue
    history=Path("work/mid",w+".audit").read_text().splitlines()[5:]
    assert len(history)==91
    p=at/(w+".samples")
    if h==4:p.write_text('\n'.join(history)+'\n')
    else:
        assert p.read_text().splitlines()==history==Path('runs/records',w+'.samples').read_text().splitlines()[:91]
if bad:raise RuntimeError(('Investigate outcome before scoring',bad))
PY
    bash analysis/src/checkpoint.sh "$h" >"work/horizon$h.log" 2>&1
    python analysis/src/review.py "$h" "$folder"
    python analysis/src/independent.py "$folder"
    if ((h==8)); then python analysis/src/review.py 8; fi
    shasum -a 256 "$folder"/*.csv > work/verified$h
    echo "Verified $h trillion" "$(date -u)"
done
