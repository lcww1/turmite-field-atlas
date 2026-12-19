#!/bin/bash
# Usage: bash replay.sh DECISIONS HIGHWAY_JS FRESH_DIR [GOLLY_BRIDGE_ROOT]
set -euo pipefail
test "$#" -eq 3 || test "$#" -eq 4
export PYTHONDONTWRITEBYTECODE=1
here=$(cd "$(dirname "$0")" && pwd)
dest=$3
D=$1
sourcefile=$2
mkdir "$dest"
shift 3
python3 -B "$here/rectangle.py" "$sourcefile" "$dest/test" "$@" |tee "$dest/run.txt"
python3 -B "$here/phase.py" "$dest/test/classes.csv" "$D" "$dest/phase.csv" |tee "$dest/phase.txt"
python3 -B "$here/clip.py" "$dest/test" "$dest/large.csv" |tee "$dest/clip.txt"
cmp "$here/classes.csv" "$dest/test/classes.csv"
cmp "$here/literal.csv" "$dest/test/literal.csv"
cmp "$here/phase.csv" "$dest/phase.csv"
cmp "$here/large.csv" "$dest/large.csv"
if [ "$#" = 1 ]; then
    cmp "$here/run.txt" "$dest/run.txt"
fi
echo "All numeric tables reproduced"
