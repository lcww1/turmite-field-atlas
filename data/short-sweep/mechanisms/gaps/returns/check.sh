#!/bin/bash
set -euo pipefail
# Parameters are the compiled Traffic directory, turmite-lean checkout and fresh scratch.
here=$(cd "$(dirname "$0")" && pwd)
modules=$1
base=$2
mkdir -p "$3"
cd "$3"
export LEAN_NUM_THREADS=1 LEAN_PATH="$PWD:$modules:$base/.lake/build/lib/lean"
cp "$here/Returns.lean" .
lean --version
shasum -a 256 Returns.lean
lean -o Returns.olean Returns.lean
leanchecker --verbose Returns
