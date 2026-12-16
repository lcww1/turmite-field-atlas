#!/bin/bash
# An additional pre-set segment from the 7.75 trillion continuation state.
set -euo pipefail
tail -n +2086 output/extra.state > work/last.state
grep -q ' 7750000000000 ' work/last.state
sed 's#7440000000000ULL#8000000000000ULL#;s#work/check#work/last#g' work/second.cpp >work/last.cpp
clang++ -std=c++17 -O3 -mcpu=native work/last.cpp -o work/last
work/last 2>checks/last.log &
pid=$!
work/advance 23 work/last.state 8000000000000 output/final
wait "$pid"
tail -n +2 output/final.csv | cmp - work/last.events
a=$(head -1 work/last.state | awk '{print $6+2}')
tail -n +"$a" output/final.state | cmp - work/last.end
head -1 work/last.end
