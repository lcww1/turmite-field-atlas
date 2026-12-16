#!/bin/bash
# Run from a separate copy of the arrivals directory.
set -euo pipefail
mkdir -p work/data checks output
cp input/23-late.state work/data/
python3 -B source/split.py
python3 -B source/pins.py input 2,4,6,9 23 1000000000000 > output/further.csv 2> checks/further.log
python3 -B source/adapt.py
for name in advance one two inspect episodes
do
  clang++ -std=c++17 -mcpu=native -O3 -I/opt/homebrew/include "source/$name.cpp" -L/opt/homebrew/lib -lzstd -lz -o "work/$name"
done
clang++ -std=c++17 -mcpu=native -O3 work/second.cpp -o work/second
for n in 18 23
do
    work/episodes "$n" > "output/episodes$n.csv"
done
if [[ "${1:-}" == "--local" ]]
then
    python3 -B source/audit.py
    python3 -B source/frozen.py
python3 -B source/repairs.py
python3 -B source/recheck.py
    python3 -B source/rank.py
    shasum -a 256 -c future.sha256
    exit 0
fi
work/one 2>output/early.log
work/two
cmp output/early.end work/two.end
cmp output/early.events work/two.events
python3 -B source/extend.py
work/inspect 2>checks/inspect.log
work/advance 23 work/initial 7440000000000 output/late
work/second 2>checks/second.log
tail -n +2086 output/late.state | cmp - work/check.end
tail -n +2 output/late.csv | cmp - work/check.events
bash source/more.sh
bash source/last.sh
python3 -B source/audit.py --raw
python3 -B source/frozen.py
python3 -B source/repairs.py
python3 -B source/recheck.py
python3 -B source/rank.py
shasum -a 256 -c future.sha256
python3 -B source/figure.py

