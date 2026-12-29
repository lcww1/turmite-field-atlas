#!/usr/bin/env bash
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1 LC_ALL=C
root=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
for name in ledger contacts breaches directlog later before;do
  zstd -qdc "$root/data/$name.zst" >"$name"
done
python3 "$root/work/verify.py" > receipt
python3 "$root/work/origins.py" >> receipt
python3 "$root/work/reversed.py" >> receipt
python3 "$root/work/parallel.py" >> receipt
python3 "$root/work/after.py" >> receipt
python3 "$root/work/back.py" >> receipt
for name in receipt competition.csv origins.csv reversed.csv parallel.csv site12.csv before.csv;do
  cmp "$root/$name" "$name"
done
cat receipt
if [[ "${1:-}" == --lean ]]; then
  cp "$root"/proof/{*.lean,lean-toolchain,replay_exact.py} .
  export LEAN_PATH=.
  for mod in FortyTwo Constraints Bridge Boundary Returns Reversed;do
    lean -o "$mod.olean" "$mod.lean"
  done
  python3 replay_exact.py FortyTwo Constraints Bridge Boundary Returns Reversed
fi
