#!/bin/bash
# Complete training and freeze everything needed to score the next cycles.
set -euo pipefail
test ! -f plans/lock.sha256
test -z "$(find work/test -name '*.log' -print -quit)"
shasum -a 256 -c plans/design.sha256
python3 -B source/collect.py train
python3 -B source/models.py train
python3 -B source/score.py train
date -u > plans/locked.utc
shasum -a 256 plans/{previous.csv,panels.csv,design.sha256,protocol.md,models.json,locked.utc} source/*.{py,cpp,hpp,sh} output/{baseline,train,train-proofs}.csv output/{baseline-samples,train-samples,train-predict}.csv.gz > plans/lock.sha256
shasum -a 256 -c plans/lock.sha256 > checks/freeze.log
