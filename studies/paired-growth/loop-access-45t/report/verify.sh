#!/bin/sh
# Run from the directory containing report. All optional builds use work/.
set -eu
export PYTHONDONTWRITEBYTECODE=1 PYTHONPATH="$PWD/report/code:$PWD/report/witness"
py=${PYTHON:-python3}
(cd report
 for manifest in SHA256SUMS reference/locked.sha256 reference/survival.sha256 reference/decision.sha256 reference/forecast33.sha256 reference/advance45.sha256 reference/growth45.sha256; do
   shasum -a 256 -c "$manifest" >/dev/null
 done
 cmp raw/input.sha256 input/SHA256SUMS
 (cd input; shasum -a 256 -c SHA256SUMS >/dev/null)
 (cd raw; shasum -a 256 -c complete.sha256 >/dev/null)
 (cd resume; shasum -a 256 -c state.sha256))
"$py" report/code/register31.py --check
"$py" report/code/register31.py --end --check
"$py" report/examples/check.py
"$py" report/examples/history37.py
"$py" report/examples/bypass37.py
"$py" report/examples/balance37.py
"$py" report/examples/square37.py
"$py" report/examples/resolve38.py
"$py" report/examples/chain38.py
"$py" report/code/restart45.py
"$py" report/code/junction.py --check
"$py" report/code/tables30.py --check
"$py" report/code/prefix30.py --check
for test in physical31 score31 routes31 cuts31 test31 refine31 survival32 check32 last32 outer32 contact32 arrival32; do
    "$py" "report/code/$test.py" --check
done
build(){
    mkdir -p work
    for unit in "$@";do
        "${CXX:-c++}" -std=c++20 -O3 "report/code/$unit.cpp" -o "work/$unit"
    done
}
build before33 truth33 peel38 rewind39 gate43
"$py" report/examples/span44.py
"$py" report/examples/east44.py
"$py" report/examples/price45.py
"$py" report/examples/column45.py
for unit in experiment33 models33 named33 compare33 check45 reconcile45;do
    "$py" report/code/$unit.py --check
done
"$py" report/examples/history39.py
"$py" report/examples/early39.py
"$py" report/examples/swap39.py
mkdir -p work
"$py" report/examples/thread39.py
"$py" report/examples/exchange40.py
"$py" report/examples/strip40.py
for unit in return40 contrast40 growth40 nextvisit40 seam41 prepare41 barrier41 approach41 order42 rejoin42 release42 routes43 north43 east43 centre43; do
    "$py" "report/examples/$unit.py"
done
"$py" report/code/motifs40.py report/raw work/replicate45
cmp work/replicate45.csv report/data/motifs45.csv
cmp work/replicate45.hits.csv report/data/motifs45.hits.csv
for mode in "$@";do
    case "$mode" in
        --waits) build wait local4 before
            mkdir -p work/translated-tests work/waits
            "$py" report/code/race29.py --check
            "$py" report/code/race29.py --control --check
            if test -f report/data/longer/race.csv; then
                "$py" report/code/more29.py --check
            else
                "$py" - <<'PY'
from observe import read, need
tables = "report/data/"
clock = {(r["group"],r["trial"]):int(r["home"]) for r in read(tables+"windows.csv")}
need(all(r["complete"]=="1" or clock[r["group"],r["trial"]]+10**9>=45000000000000 for r in read(tables+"race.csv")))
PY
            fi
            "$py" report/code/triggers29.py --check
            "$py" report/code/sites30.py --check ;;
        --forecast) build ahead45 extra45
            "$py" report/code/advance45.py --replay
            "$py" report/code/read45.py --replay
            "$py" report/code/connection45.py --replay
            "$py" report/code/growth45.py --replay ;;
        --context) "$py" report/code/times45.py --prior --check ;;
        --reverse) "$py" report/code/reverse45.py ;;
        --ledger) build cycle_scan
            "$py" report/code/ledger45.py ;;
        --lean) sh report/lean/check.sh ;;
        --vector) build independent
            "$py" report/code/independent.py ;;
        --search) build translated before
            mkdir -p work/translated-tests work/waits
            "$py" report/code/translated.py --check
            "$py" report/code/samples.py --check ;;
        *) echo "Unknown option $mode" >&2;exit 2 ;;
    esac
done
"$py" report/code/review28.py "$@"
"$py" report/code/results45.py --check
echo "All requested checks passed."
