#!/bin/sh
set -eu
# Run from the parent directory of report. Require Lean 4.35.0.
export LEAN_PATH="$PWD/work/kernel"
export LEAN_NUM_THREADS=3
mkdir -p "$LEAN_PATH"
lean --version
modules=$(cat report/lean/modules)
for f in $modules;do
    lean -DwarningAsError=true -o "$LEAN_PATH/$f.olean" "report/lean/$f.lean"
done
leanchecker $modules
echo 'Kernel check passed.'
