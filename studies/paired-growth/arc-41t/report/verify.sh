#!/bin/sh
# Run from the directory containing report. All optional builds use work/.
set -eu
export PYTHONDONTWRITEBYTECODE=1 PYTHONPATH="$PWD/report/code:$PWD/report/witness"
py=${PYTHON:-python3}
(cd report
 for manifest in SHA256SUMS reference/locked.sha256 reference/survival.sha256 reference/decision.sha256 reference/forecast33.sha256 reference/advance41.sha256; do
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
"$py" report/code/restart41.py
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
build before33 truth33 peel38
for unit in experiment33 models33 named33 compare33 check41 memory41;do
    "$py" report/code/$unit.py --check
done
"$py" report/examples/history39.py
"$py" report/examples/early39.py
"$py" report/examples/swap39.py
mkdir -p work
"$py" report/examples/thread39.py
"$py" report/examples/exchange40.py
"$py" report/examples/strip40.py
for unit in return40 contrast40 growth40 nextvisit40 seam41 prepare41 barrier41 approach41; do
    "$py" "report/examples/$unit.py"
done
"$py" report/code/motifs40.py report/raw work/replicate41
cmp work/replicate41.csv report/data/motifs41.csv
cmp work/replicate41.hits.csv report/data/motifs41.hits.csv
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
need(all(r["complete"]=="1" or clock[r["group"],r["trial"]]+10**9>=41000000000000 for r in read(tables+"race.csv")))
PY
            fi
            "$py" report/code/triggers29.py --check
            "$py" report/code/sites30.py --check ;;
        --forecast) build ahead41 extra41
            "$py" report/code/advance41.py --replay
            "$py" report/code/read41.py --replay ;;
        --wide) "$py" report/examples/approach41.py --wide ;;
        --multi) build multi41 extract41
            "$py" report/code/multi41.py
            "$py" report/code/arc41.py
            "$py" report/code/extract41.py
            "$py" report/code/long41.py ;;
        --exchange) build survey41
            "$py" report/code/survey41.py ;;
        --ledger) build cycle_scan
            "$py" report/code/ledger41.py ;;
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
"$py" report/code/results41.py --check
echo "All requested checks passed."
