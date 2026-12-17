#!/bin/bash
# Run in a scratch directory containing output/walk.csv.gz,
# output/capture.bin.gz and output/predictions.csv.gz.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
mkdir -p checks
for task in score tiles join; do
 python3 -B "$here/$task.py" "$here/../prior" output >"checks/$task.log"
done
python3 -B "$here/inventory.py" output >checks/inventory.log
python3 -B "$here/crosscheck.py" "$here/../prior" output >checks/crosscheck.log
tail -1 checks/score.log
tail -1 checks/crosscheck.log
