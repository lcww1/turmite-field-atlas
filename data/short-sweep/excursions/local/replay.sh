#!/bin/sh
# Run from this directory. Outputs and binaries stay in a fresh temporary directory.
set -eu
src=$(pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp cases.txt "$work"
cd "$work"
export PYTHONDONTWRITEBYTECODE=1
cxx=${CXX:-c++}
"$cxx" -std=c++17 -O3 "$src/profiles.cpp" -o profiles
./profiles
for f in radii.csv profiles.csv matches.csv; do cmp "$src/$f" "$f"; done
case "${1:-cpu}" in
    cpu) "$cxx" -std=c++17 -O3 "$src/local.cpp" -o local ;;
    vulkan)
        export XDG_CACHE_HOME="$work/cache"
        glslangValidator -V "$src/local.comp" -o local.spv
        "$cxx" -std=c++17 -O3 -DCHECK_VULKAN "$src/local.cpp" -lvulkan -o local ;;
    *) echo 'usage: sh replay.sh [cpu|vulkan]' >&2; exit 1 ;;
esac
./local > local.csv
cmp "$src/local.csv" local.csv
python3 "$src/boxes.py" > boxes.csv
cmp "$src/boxes.csv" boxes.csv
python3 "$src/splices.py" > splices.csv
cmp "$src/splices.csv" splices.csv
python3 "$src/check.py"
echo 'All six CSV files reproduced'
