#!/bin/bash
# An additional pre-set segment from the first matched continuation state.
set -euo pipefail
tail -n +2086 output/late.state > work/more.state
grep -q ' 7440000000000 ' work/more.state
sed 's#7440000000000ULL#7750000000000ULL#;s#work/check#work/more#g' work/second.cpp >work/more.cpp
clang++ -std=c++17 -O3 -mcpu=native work/more.cpp -o work/more
work/more 2>checks/more.log &
pid=$!
work/advance 23 work/more.state 7750000000000 output/extra
wait "$pid"
tail -n +2 output/extra.csv | cmp - work/more.events
a=$(head -1 work/more.state | awk '{print $6+2}')
tail -n +"$a" output/extra.state | cmp - work/more.end
head -1 work/more.end
