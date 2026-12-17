#!/bin/bash
# Run in an empty scratch directory. Supply path to this proof folder.
set -euo pipefail
src=$(cd "$1" && pwd -P)
mkdir lean-check
cd lean-check
cp "$src"/library/*.lean "$src"/*.lean .
export LEAN_NUM_THREADS=1 LEAN_PATH="$PWD"
lean --version
for m in StripGeometry StretchGeometry Motion Volume VisitReduction BlockClock GateBridge FiniteExit Signals Descent Dyadic Tiles Stack Amount TwoPass Control;do
 lean -j1 -M1550 -s40000 -DElab.async=false -o "$m.olean" "$m.lean"
 leanchecker --verbose "$m"
done



# The transitive dependencies of the bridge come from the companion
# memory study and its pinned Highways baseline. Build in dependency order.
cp -R "$src/north-lib/TurmiteLean" .
while read -r m;do
 f=${m//./\/}
 lean -j1 -M1550 -s40000 -DElab.async=false -o "$f.olean" "$f.lean"
 leanchecker --verbose "$m"
done < "$src/north-lib/modules.txt"
lean -j1 -M1550 -s40000 -DElab.async=false -o North.olean North.lean
leanchecker --verbose North
