#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
python3 -B audit.py | tee "$tmp/log"
cmp "$tmp/log" receipt
python3 -B family.py | cmp - family.txt
python3 -B highways.py | cmp - highways.csv
python3 -B geometry.py
if [[ "${1:-}" == --lean ]]; then
  cp proof/*.lean proof/lean-toolchain proof/replay_exact.py "$tmp"
  cd "$tmp"
  export LEAN_PATH=.
  for name in FortyTwo Constraints Bridge Sweep Direct; do
    lean -o "$name.olean" "$name.lean"
  done
  python3 -B replay_exact.py FortyTwo Constraints Bridge Sweep Direct
fi
