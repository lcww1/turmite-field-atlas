#!/bin/sh
# Run from the publication directory. Only Lean and its standard library are required.
set -eu
export LEAN_PATH="${BUILD_DIR:-$PWD/build}"
mkdir -p "$LEAN_PATH"
lean --version
modules="West Flow Paint Excursion Axis Earlier PairBounds PairMoves TwoCells PairRate"
if [ "${1:-}" = "--witness" ]; then
  modules="$modules Replay ReplayLogic Attain Sharp"
fi
for m in $modules; do
  lean -DwarningAsError=true -o "$LEAN_PATH/$m.olean" "lean/$m.lean"
done
leanchecker $modules
echo 'Check passed.'
