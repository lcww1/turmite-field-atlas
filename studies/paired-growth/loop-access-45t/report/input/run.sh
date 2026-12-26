#!/bin/bash
set -eu
umask 077
test ! -e walk.csv
export REGISTER_GROWTH=1
nice -n 15 ./access RLLLLRRRRR walk 45000000000000 forty-four-trillion.head forty-four-trillion.bin watch.txt foot focus.txt 2>walk.log
sha256sum block-receipts.csv walk.csv walk.bin walk.events walk.trials walk.images walk.outer walk.west walk.signals walk.focus walk.colours walk.links walk.touches walk.plans walk.forecasts walk.boards walk.checks walk.early walk.cuts walk.forward walk.entries walk.fields > complete.tmp
mv complete.tmp complete.sha256
