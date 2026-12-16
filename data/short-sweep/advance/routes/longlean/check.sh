#!/bin/bash
set -euo pipefail
: "$1"
export PATH="$(lean --print-prefix)/bin:$PATH"
export LEAN_NUM_THREADS=1
lean --version
test "$(cat lean-toolchain)" = leanprover/lean4:v4.34.1
mkdir "$1"
export LEAN_PATH="$(cd "$1" && pwd)"
modules=(GWalk GPorts GRows GPeriod GCyclic GOrders GSigns GData GProof)
for part in "${modules[@]}"; do
    echo "build $part"
    lean -o "$LEAN_PATH/$part.olean" "$part.lean"
done
for part in "${modules[@]}"; do
    echo "kernel $part"
    leanchecker --verbose "$part"
done
echo "all ${#modules[@]} builds and replays passed"
