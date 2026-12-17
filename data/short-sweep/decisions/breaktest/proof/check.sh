#!/bin/bash
# Run inside a fresh scratch directory.
set -euo pipefail
src=$(cd "$1" && pwd -P)
mkdir lean-check
cd lean-check
cp "$src"/*.lean .
export LEAN_PATH="$PWD" LEAN_NUM_THREADS=1
lean --version
for m in StripGeometry StretchGeometry Motion Volume Inventory Return;do
  lean -j1 -M1450 -s30000 -DElab.async=false -o "$m.olean" "$m.lean"
  leanchecker --verbose "$m"
done
