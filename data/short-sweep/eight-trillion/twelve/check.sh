#!/usr/bin/env bash
# Supply the two source bundles and a fresh absent scratch directory.
set -euo pipefail
root=$(cd "$(dirname "$0")" && pwd)
mkdir "$3"
out=$(cd "$3" && pwd)
bash "$root/replay.sh" "$out/run"
bash "$root/interpret.sh" "$1" "$2" "$out/run" "$out/interpretation"
