#!/bin/bash
set -euo pipefail
cd "$D"
export BRIDGE="$D/work/gbridge" OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1
h="$1"
case $h in
  2) src=$S/work/live ;;
  4) src=$D/work/mid ;;
  8) src=$D/work/live ;;
  *) exit 1 ;;
esac
mkdir -p "work/bridge$h"
# Iterate over paths in frozen order. A partial bridge check never overwrites a previous run.
while IFS= read -r w; do
  if [[ "$h" != "2" ]] && ! grep -Eq '^(halfway|complete) ' "runs/blocks/$w-$((5*h)).txt" 2>/dev/null; then continue; fi
  if [ ! -f "work/bridge$h/$w/matches.csv" ];then
    if [ -d "work/bridge$h/$w" ];then mv "work/bridge$h/$w" "work/bridge$h/$w-interrupted-$(date -u +%s)"; fi
    python -B analysis/src/bridge_check.py "$src" "work/bridge$h" "$w"
  fi
done < <(tail -n+2 freeze/predictions.csv|cut -d, -f1)
python -B analysis/src/measure.py "$h" "$src" "work/bridge$h"
python -B analysis/src/outline.py
date -u
