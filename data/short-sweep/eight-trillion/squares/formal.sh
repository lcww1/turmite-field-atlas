#!/usr/bin/env bash
# Lean 4.34.1, standard library only. Build modules serially in a fresh directory.
set -euo pipefail
root=$(cd "$(dirname "$0")" && pwd)
mkdir "$1"
out=$(cd "$1" && pwd)
export LEAN_PATH="$out"
cd "$root"
lean --version >"$out/lean.log"
for f in StripGeometry StretchGeometry Motion Copies Section Block Bounds Infinite Palette Frontiers Packed Finite Rows Small East Twelve Sixteen Main Checkpoints; do
    echo "Checking $f"
    lean -j1 -o "$out/$f.olean" "$f.lean" >>"$out/lean.log"
done
cat "$out/lean.log"
if grep -Ei 'sorry|admit|native_decide|warning:|error:' "$out/lean.log"; then
    echo 'Unexpected Lean diagnostic' >&2
    exit 1
fi
for t in clockwise clockwise_small east four five six all_clockwise all_east twelve_join sixteen_join east_join; do
    grep -Fq "'StripMotion.$t' depends on axioms: [propext, Classical.choice, Quot.sound]" "$out/lean.log"
done
