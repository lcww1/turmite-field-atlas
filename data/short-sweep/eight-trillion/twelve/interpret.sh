#!/usr/bin/env bash
# Verify the geometric interpretation from clean sources, with the
# packed replay checked separately. No generated proof inputs are reused
# from other studies.
set -euo pipefail
root=$(cd "$(dirname "$0")" && pwd)
core=$(cd "$1" && pwd)
kernel=$(cd "$2" && pwd)
run=$(cd "$3" && pwd)
mkdir "$4"
out=$(cd "$4" && pwd)
mkdir "$out/extra" "$out/local"
grep -Fq "'Blank12.whole' does not depend on any axioms" "$run/check.log"
bash "$core/formal.sh" "$out/core" >"$out/core.log"
export LEAN_PATH="$out/extra:$out/core"
lean --version >"$out/lean.log"
cd "$kernel"
for name in Pulse Cone Digits Series Circuit Schedule Entrance Future Support Area Measure Metered; do
    echo "Checking $name"
    lean -j1 -o "$out/extra/$name.olean" "$name.lean" >>"$out/lean.log"
done
export LEAN_PATH="$out/local:$run/compiled:$out/extra:$out/core"
cd "$root"
for module in Arithmetic Lattice Tables Edges Census Visits Setup Returns Extra Laps Corners Peek Samples Boxes Contour Segments Extents Fill BoxChecks Street Split Threshold Changes Crossings Result Controls Final; do
    name=Tk$module
    echo "Checking $name"
    lean -j1 -s262144 -o "$out/local/$name.olean" "$name.lean" >>"$out/lean.log"
done
if grep -Ei 'sorry|admit|native_decide|warning:|error:' "$out/lean.log"; then
    echo 'Unexpected Lean diagnostic' >&2
    exit 1
fi
grep -F "'Blank12.whole' does not depend on any axioms" "$out/lean.log"
grep -F "'Blank12.from_blank' depends on axioms: [propext, Classical.choice, Quot.sound]" "$out/lean.log"
echo 'Verified the packed replay and all conclusions.'
