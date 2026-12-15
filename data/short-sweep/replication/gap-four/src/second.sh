#!/bin/bash
set -euo pipefail
o=$1
e=$2
mkdir "$o/second"
export GROUPS_FILE="$o/second/three.txt"
echo LRRRLRRRRRRRRR LRRRRRRRRRLRRR LRRRRRRRRRRLRRR > "$GROUPS_FILE"
"$e/group" LRRRLRRRRRRRRR "$o/second/LRRRLRRRRRRRRR" 100000000000 3800 100000000
for n in 22 23 24; do
  word=LR
  for ((i=4; i<n; i++)); do word+="L"; done
  word+="RL"
  t=$(awk -F, '$1==10000000{print $2}' "$o/centre/n$n.checks")
  "$e/literal" "$word" "$o/second/n$n" "$t" "$t"
done
"$e/literal" LRRRLRRRRRRRRRR "$o/second/square" 12434411 12434411
"$e/literal" LLLRLLLLLLLLLR "$o/second/square14" 512319 512319
"$e/literal" LLLRLLLLLLLLLLR "$o/second/square15-K11" 519304 519304
