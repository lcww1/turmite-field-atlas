#!/bin/bash
# Arguments are the archived decisions directory and a new scratch directory.
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd -P)
base=$(cd "$1/columns/proof" && pwd -P)
mkdir "$2"
cd "$2"
cp "$base"/library/*.lean "$base"/GateBridge.lean "$src"/{Ports,Validity,Repair,Conflict,Consequence}.lean .
export LEAN_NUM_THREADS=1 LEAN_PATH=$PWD
lean --version
for m in StripGeometry StretchGeometry Motion Volume VisitReduction BlockClock GateBridge Ports Validity Repair Conflict Consequence; do
    lean -j1 -M1550 -s50000 -DElab.async=false -o "$m.olean" "$m.lean"
    leanchecker --verbose "$m"
done
