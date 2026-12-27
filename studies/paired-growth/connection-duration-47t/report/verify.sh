#!/bin/sh
# From the parent of report/. Python 3.10+.
set -eu
py=${PYTHON:-python3}
export PYTHONPATH="$PWD/report/code:$PWD/report/witness" PYTHONDONTWRITEBYTECODE=1
verify(){
 if command -v sha256sum >/dev/null;then sha256sum --quiet -c "$1"
 else shasum -a 256 -c "$1" > /dev/null;fi
}
(cd report
 verify SHA256SUMS
 for manifest in reference/*.sha256;do verify "$manifest";done
 cmp raw/input.sha256 input/SHA256SUMS
 (cd raw;verify complete.sha256)
 (cd input;verify SHA256SUMS)
 (cd resume;verify state.sha256))
echo 'Manifests verified'
"$py" report/code/checkpoint47.py
"$py" report/code/endpoints47.py
"$py" report/code/check47.py
"$py" report/code/reconcile47.py
"$py" report/code/results47.py --check
"$py" report/code/attribution47.py
"$py" report/code/dynamic47.py
"$py" report/code/landmark47.py
for item in centre47 eastern46 pair46 duration47 swing47 branches47 view47;do "$py" "report/examples/$item.py";done
build(){
 mkdir -p work
 "${CXX:-c++}" -O3 -std=c++20 "report/code/$1.cpp" -o "work/$2"
}
for opt in "$@";do
 case "$opt" in
 --lean)
    export LEAN_PATH="$PWD/work/lean47"
    mkdir -p "$LEAN_PATH"
    for m in Survival Forward Alignment47 Prefix47;do
        lean -DwarningAsError=true -o "$LEAN_PATH/$m.olean" "report/lean/$m.lean"
    done
    leanchecker Prefix47
    leanchecker Alignment47;;
 --controls)
    "$py" report/examples/hybrids47.py;;
 --forecast)
    build extra47 extra47
    "$py" report/code/growth47.py --replay
    "$py" report/code/strict47.py --replay;;
 --counters)
    # Separate checkpoint-by-checkpoint replays take substantial CPU time.
    build home_index home_index
    build capture capture-run
    build five47 five47
    mkdir -p work/run
    for p in csv bin focus outer links;do
      if test -e "work/run/walk.$p";then cmp "report/raw/walk.$p" "work/run/walk.$p"
      else cp "report/raw/walk.$p" "work/run/walk.$p";fi
    done
    "$py" report/code/home_index.py
    "$py" report/code/capture.py
    "$py" - <<'PY'
from cohort47 import *
import cohort47
cohort47.STORE=Path('work/recovered.gz')
cohort47.collect()
check(decompress(cohort47.STORE.read_bytes())==decompress(STORE.read_bytes()))
PY

    "$py" report/code/continuous.py
    "$py" report/code/scan47.py
    "$py" report/code/results47.py --check --five;;
 *) echo "Unknown flag $opt" >&2;exit 2;;
 esac
done
(cd report;verify SHA256SUMS)
echo 'Requested checks passed.'
