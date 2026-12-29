#!/usr/bin/env bash
# Pass a turmite-lean checkout containing the revision below. No changes
# are made to that repository. Requires Lean 4.34.1 on PATH or via elan.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
ref=764a3c617c38149d0c51793cbf034d2f296c6066
src=${1:?Pass the path to a clone of lcww1/turmite-lean}
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
git -C "$src" archive "$ref":studies/four-edges | tar -xf - -C "$scratch"
cd "$scratch"
cp "$here"/{Corridor,Audit45}.lean .
lake build FourEdges
lake env lean -o .lake/build/lib/lean/Corridor.olean Corridor.lean >result
lake env lean -s1048576 Audit45.lean >>result
cat result
cmp result "$here/../data/lean.log"
