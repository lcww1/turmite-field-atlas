#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/work"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp Wave.lean lean-toolchain replay_exact.py "$tmp"
cd "$tmp"
export LEAN_PATH=.
lean -o Wave.olean Wave.lean
python3 replay_exact.py Wave
