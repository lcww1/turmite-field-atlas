#!/usr/bin/env bash
# Fresh serial Lean verification with regeneration of every packet input.
set -euo pipefail
root=$(cd "$(dirname "$0")" && pwd)
base=$(cd "$1" && pwd)
mkdir "$2"
out=$(cd "$2" && pwd)
mode=${3:-full}
case "$mode" in
  full|long) ;;
  *) echo 'Choose full or long.' >&2; exit 1 ;;
esac
export PYTHONDONTWRITEBYTECODE=1
cd "$root"
mkdir "$out/inputs" "$out/lean"
python3 -B generate.py "$base" "$out/inputs" >"$out/generator.log"
for src in "$out"/inputs/*.lean; do
  cmp "$src" "$(basename "$src")"
done
bash "$base/formal.sh" "$out/core" >"$out/core.log"
export LEAN_PATH="$out/lean:$out/core"
lean --version >"$out/lean.log"
check_one() {
    echo "Checking $1"
    lean -j1 -o "$out/lean/$1.olean" "$1.lean" >>"$out/lean.log"
}
for f in Pulse Cone Digits Series Circuit Schedule Joins Entrance Start Step0 Step1 End0 End1 Clocks CubicClock Future Support Area Measure Metered Gains Growth Limit Long; do
    check_one "$f"
done
expect=long
if [ "$mode" = full ]; then
    for f in Case14 Case21 Case27 Case33 Case39 Case45 Case51 Case57 Case63 Case69 Case75 Case81 Case87 Case93 Case99 Case105 Case111 Case117 Progression Conclusions Controls; do
        check_one "$f"
    done
    expect="long cubic_square extended_square fourteen boundary"
fi
if grep -Ei 'sorry|admit|native_decide|warning:|error:' "$out/lean.log"; then
    echo 'Unexpected Lean diagnostic' >&2
    exit 1
fi
for t in $expect; do
    grep -F "'Cubic.$t' depends on axioms: [propext, Classical.choice, Quot.sound]" "$out/lean.log"
done
echo "All $mode kernel checks passed."
