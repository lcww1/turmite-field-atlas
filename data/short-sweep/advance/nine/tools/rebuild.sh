#!/bin/sh
# Apply these overlays only in a disposable copy of the pinned source tree.
set -eu
base=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
mod=TurmiteLean.Highways.SingleRight
export LEAN_NUM_THREADS=1
python3 -B "$base/tools/install.py"
case $1 in
  index)
    lake build "$mod.NineIndex" "$mod.FirstEvents" "$mod.Grouping"
    lake env leanchecker --verbose "$mod.NineIndex" "$mod.FirstEvents" "$mod.Grouping" ;;
  parent)
    # From scratch: rebuild the old large histories and their extra low cases.
    sh scripts/single_right_reuse/check.sh all
    sh scripts/single_right_reuse/check.sh replay
    lake build "$mod.CombinedProgress" "$mod.Queue"
    python3 -B scripts/single_right_classification/finite.py --quick --grid 1312 624 36 --horizontal 41
    python3 -B scripts/single_right_classification/finite.py --quick --grid 1442 670 72 45
    lake build "$mod.FrontierProgress"
    lake env python3 -B "$base/tools/replay.py" prior ;;
  nine)
    # Run after parent, or on a verified existing build with the same imports.
    python3 -B "$base/tools/inputs.py"
    lake build "$mod.Checked9" "$mod.NineIndex" "$mod.NineOnsets" "$mod.NineProgress"
    lake env python3 -B "$base/tools/replay.py" new
    lake env lean "$base/tools/Audit.lean" ;;
  *)
    echo 'select index, parent or nine' >&2; exit 2 ;;
esac
lake build
