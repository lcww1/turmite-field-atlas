#!/bin/sh
set -eu
export LEAN_NUM_THREADS=2 LEAN_PATH="$PWD/build"
mkdir -p build
lean --version
for m in West Flow Paint Excursion Survival Forward Natural50 Survival55 Square60 Count60;do
    lean -DwarningAsError=true -o "build/$m.olean" "$m.lean"
done
leanchecker Count60
