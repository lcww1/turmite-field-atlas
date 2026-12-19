#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$1"
cd "$1"
export LEAN_NUM_THREADS=1 LEAN_PATH="$PWD"
python3 -B "$here/source/census.py" "$here/data/bands.csv" > Census.lean
cmp Census.lean "$here/returns/Census.lean"
lean --version
shasum -a 256 Census.lean
lean -o Census.olean Census.lean
leanchecker --verbose Census
