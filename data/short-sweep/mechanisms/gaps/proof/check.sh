#!/bin/bash
set -euo pipefail
# Arguments: decisions tree, compiled turmite-lean checkout, empty scratch directory.
here=$(cd "$(dirname "$0")" && pwd)
src=$1
base=$2
mkdir -p "$3"
cd "$3"
export LEAN_NUM_THREADS=2 LEAN_PATH="$PWD:$base/.lake/build/lib/lean"
cp "$src"/gaps/lean/{TerminalLoad,GapClock,BandClock}.lean .
cp "$here/Traffic.lean" .
lean --version
for mod in TerminalLoad GapClock BandClock Traffic; do
    shasum -a 256 "$mod.lean"
    lean -o "$mod.olean" "$mod.lean"
    leanchecker --verbose "$mod"
done
