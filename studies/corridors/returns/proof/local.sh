#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
cp "$here"/../../work/{Wave.lean,lean-toolchain,replay_exact.py} "$here"/{Lower,FortyTwo}.lean "$scratch/"
cd "$scratch"
export LEAN_PATH=.
for name in Wave Lower FortyTwo;do
  lean -o "$name.olean" "$name.lean"
done
python3 replay_exact.py Wave Lower FortyTwo
