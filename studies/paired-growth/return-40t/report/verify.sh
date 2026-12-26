#!/bin/sh
# Run from the directory containing report. All optional builds use work/.
set -eu
export PYTHONDONTWRITEBYTECODE=1 PYTHONPATH="$PWD/report/code:$PWD/report/witness"
py=${PYTHON:-python3}
(cd report
 for manifest in SHA256SUMS reference/locked.sha256 reference/survival.sha256 reference/decision.sha256 reference/forecast33.sha256 reference/advance40.sha256; do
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
"$py" report/code/restart40.py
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
for unit in experiment33 models33 named33 compare33 check40 memory40;do
    "$py" report/code/$unit.py --check
done
"$py" report/examples/history39.py
"$py" report/examples/early39.py
"$py" report/examples/swap39.py
mkdir -p work
"$py" report/examples/thread39.py
"$py" report/examples/exchange40.py
"$py" report/examples/strip40.py
"$py" report/code/countercheck40.py
"$py" report/examples/return40.py --csv work/check-logic40.csv
cmp work/check-logic40.csv report/data/logic40.csv
"$py" report/examples/contrast40.py --csv work/check-contrast40.csv
cmp work/check-contrast40.csv report/data/contrast40.csv
"$py" report/examples/growth40.py --csv work/check-growth40.csv
cmp work/check-growth40.csv report/data/growth40.csv
"$py" report/examples/nextvisit40.py
cmp report/examples/nextvisit40.csv report/data/nextvisit40.csv
"$py" report/code/motifs40.py report/raw work/replicate40
cmp work/replicate40.csv report/data/motifs40.csv
cmp work/replicate40.hits.csv report/data/motifs40.hits.csv
for mode in "$@";do
    case "$mode" in
        --deep)
            build codec39 rescue40 rewind39 halfback40
            "$py" report/code/rescue40.py --check
            "$py" report/code/beyond40.py 20 --check
            "$py" report/code/countercheck40.py --compare ;;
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
need(all(r["complete"]=="1" or clock[r["group"],r["trial"]]+10**9>=40000000000000 for r in read(tables+"race.csv")))
PY
            fi
            "$py" report/code/triggers29.py --check
            "$py" report/code/sites30.py --check ;;
        --forecast) build ahead40 extra40
            "$py" report/code/advance40.py --replay
            "$py" report/code/read40.py --replay ;;
        --exchange) build survey40
            "$py" report/code/survey40.py ;;
        --ledger) build cycle_scan
            "$py" report/code/ledger40.py ;;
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
"$py" report/code/results40.py --check
echo "All requested checks passed."
