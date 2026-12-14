#!/usr/bin/env bash
# Check all 17,582,860 steps. Compiles the packed trajectory without
# importing the geometric results. A separate proof interprets it.
set -euo pipefail
root=$(cd "$(dirname "$0")" && pwd)
mkdir "$1"
out=$(cd "$1" && pwd)
mkdir "$out/source" "$out/compiled"
export LEAN_PATH="$out/compiled"
export PYTHONDONTWRITEBYTECODE=1
cd "$root"
c++ -std=c++17 -O3 states.cpp -o "$out/states"
"$out/states" | python3 -B prepare.py "$out/source"
lean --version >"$out/check.log"
lean -j1 -o "$out/compiled/TkKernelMove.olean" TkKernelMove.lean >>"$out/check.log"
cd "$out/source"
for file in TkPart*.lean TkReplay.lean; do
  name=${file%.lean}
  echo "Checking $name"
  lean -j1 -s262144 -o "$out/compiled/$name.olean" "$file" >>"$out/check.log"
done
if grep -Ei 'sorry|admit|native_decide|warning:|error:' "$out/check.log"; then
    echo 'Unexpected Lean diagnostic' >&2
    exit 1
fi
grep -F "'Blank12.whole' does not depend on any axioms" "$out/check.log"
