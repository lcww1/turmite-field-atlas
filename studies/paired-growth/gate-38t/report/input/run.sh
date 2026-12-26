#!/bin/bash
set -eu
umask 077
test ! -e walk.csv
nice -n 15 ./access RLLLLRRRRR walk 38000000000000 thirty-seven-trillion.head thirty-seven-trillion.bin watch.txt foot focus.txt 2>walk.log
sha256sum walk.csv walk.bin walk.events walk.trials walk.images walk.outer walk.west walk.signals walk.focus walk.colours walk.links walk.touches walk.plans walk.forecasts walk.boards walk.checks walk.early walk.cuts walk.forward walk.entries walk.fields > complete.tmp
mv complete.tmp complete.sha256
