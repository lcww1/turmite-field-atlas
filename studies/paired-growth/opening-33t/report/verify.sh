#!/bin/sh
# Run from the directory containing report. All optional builds use work/.
set -eu
export PYTHONDONTWRITEBYTECODE=1 PYTHONPATH="$PWD/report/code:$PWD/report/witness"
py=${PYTHON:-python3}
(cd report
 for manifest in SHA256SUMS reference/locked.sha256 reference/survival.sha256 reference/decision.sha256 reference/forecast33.sha256; do
   shasum -a 256 -c "$manifest" >/dev/null
 done
 tail -2 reference/advance33.txt | shasum -a 256 -c - >/dev/null
 cmp raw/input.sha256 input/SHA256SUMS
 (cd input; shasum -a 256 -c SHA256SUMS >/dev/null)
 (cd raw; shasum -a 256 -c complete.sha256 >/dev/null)
 (cd resume; shasum -a 256 -c state.sha256))
"$py" report/code/register31.py --check
"$py" report/code/register31.py --end --check
"$py" report/examples/check.py
"$py" report/code/tables30.py --check
"$py" report/code/prefix30.py --check
for test in physical31 score31 routes31 cuts31 test31 refine31 survival32 check32 last32 outer32 contact32 arrival32 barrier33 region33; do
    "$py" "report/code/$test.py" --check
done
build(){
    mkdir -p work
    for unit in "$@";do
        "${CXX:-c++}" -std=c++20 -O3 "report/code/$unit.cpp" -o "work/$unit"
    done
}
build before33 truth33
for unit in experiment33 models33 named33 compare33 guard33 checkahead33 passage33;do
    "$py" report/code/$unit.py --check
done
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
need(all(r["complete"]=="1" or clock[r["group"],r["trial"]]+10**9>=33000000000000 for r in read(tables+"race.csv")))
PY
            fi
            "$py" report/code/triggers29.py --check
            "$py" report/code/sites30.py --check ;;
        --long) build all33 tile33 ahead33
            "$py" report/code/checkahead33.py --again
            for q in shared second;do
                cap=8589934592
                if test "$q" = second;then cap=536870912;fi
                "$py" report/code/long33.py report/reference/${q}33.json "$cap" work/before33 work/${q}-new.json
                cmp work/${q}-new.json report/data/${q}33.json
            done
            "$py" report/examples/check.py --long
            "$py" report/code/all33.py --check
            "$py" report/code/tile33.py --check ;;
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
"$py" report/code/reader33.py --check
echo "All requested checks passed."
