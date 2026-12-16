#!/bin/bash
set -euo pipefail
: "$1"
export PATH="$(lean --print-prefix)/bin:$PATH"
export LEAN_NUM_THREADS=1
lean --version
test "$(cat lean-toolchain)" = leanprover/lean4:v4.34.1
mkdir "$1"
export LEAN_PATH="$(cd "$1" && pwd)"
modules=(DWalk DPorts DRows DPeriod DCyclic DOrders DSigns DScheme DCounters
   DChoiceData DChecks DDistinguish DEnc DRealize DDetourData DRoute DSteps DAll
   Support DNetwork DTally DCert RowBank First Second Third
   FirstCounts SecondCounts ThirdCounts Joined JoinedCounts Power Layouts Cofinite Parity Forty Bridge Earlier)
for part in "${modules[@]}"; do
    echo "build $part"
    lean -o "$LEAN_PATH/$part.olean" "$part.lean"
done
for part in "${modules[@]}"; do
    echo "kernel $part"
    leanchecker --verbose "$part"
done
echo "all ${#modules[@]} builds and replays passed"
