#!/bin/sh
# Run from the directory containing report. All optional builds use work/.
set -eu
export PYTHONDONTWRITEBYTECODE=1 PYTHONPATH="$PWD/report/code:$PWD/report/witness"
py=${PYTHON:-python3}
(cd report
 for manifest in SHA256SUMS reference/locked.sha256 reference/survival.sha256 reference/decision.sha256 reference/forecast33.sha256 reference/advance43.sha256; do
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
"$py" report/code/restart43.py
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
"$py" report/code/northcheck43.py --all
"$py" report/code/eastcheck43.py --check
"$py" report/code/centrecheck43.py --check
"$py" report/code/companion43.py --check
for unit in experiment33 models33 named33 compare33 check43 memory43;do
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
"$py" report/code/motifs40.py report/raw work/replicate43
cmp work/replicate43.csv report/data/motifs43.csv
cmp work/replicate43.hits.csv report/data/motifs43.hits.csv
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
need(all(r["complete"]=="1" or clock[r["group"],r["trial"]]+10**9>=43000000000000 for r in read(tables+"race.csv")))
PY
            fi
            "$py" report/code/triggers29.py --check
            "$py" report/code/sites30.py --check ;;
        --rewind) "$py" report/code/northcheck43.py --rewind
            "$py" report/code/eastcheck43.py --rewind --check ;;
        --forward) build front43
            "$py" report/code/centrecheck43.py --forward --check ;;
        --prefix) "$py" report/code/controls43.py --check ;;
        --routes) "$py" report/code/census43.py ;;
        --capture)
            mkdir -p work/run
            for part in csv bin;do
                if test -e work/run/walk.$part;then
                    cmp work/run/walk.$part report/raw/walk.$part
                else
                    ln -s ../../report/raw/walk.$part work/run/
                fi
            done
            "${CXX:-c++}" -std=c++20 -O3 report/code/capture.cpp -o work/capture-run
            "$py" report/code/capture.py
            "$py" report/code/census43.py --capture ;;
        --forecast) build ahead43 extra43
            "$py" report/code/advance43.py --replay
            "$py" report/code/read43.py --replay ;;
        --ledger) build cycle_scan
            "$py" report/code/ledger43.py ;;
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
"$py" report/code/results43.py --check
echo "All requested checks passed."
