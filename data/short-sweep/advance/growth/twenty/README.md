# Eight exact expanding paths from the 20-letter test

The [second prospective test](../../routes/twenty/fresh20.csv) took 80 selected literal words. There were 72 certified highways and eight initially unresolved paths. The [arithmetic checker](source/verify_poly.py) now certifies an infinite expanding schedule for every one of those eight, completing this particular sample. This is a selected set of starts, with no population estimate intended.

| Word | Columns per block | Limiting fraction of moves discovering a site |
|---|---:|---:|
| [LLRLRRLLLRLLLLLLLLLL](output/polygons/LLRLRRLLLRLLLLLLLLLL.json) | 78 | 91/878 |
| [LLRLRRLLLRLLLLLLLRLR](output/polygons/LLRLRRLLLRLLLLLLLRLR.json) | 78 | 13/98 |
| [LLRLRRLLLRLLLLLLLRRL](output/polygons/LLRLRRLLLRLLLLLLLRRL.json) | 78 | 13/98 |
| [LLRLRRLLLRLLLLLLRRLL](output/polygons/LLRLRRLLLRLLLLLLRRLL.json) | 78 | 13/98 |
| [LLRLRRLLLRLLLLLLRRRR](output/polygons/LLRLRRLLLRLLLLLLRRRR.json) | 78 | 13/98 |
| [LLRLRRLLLRLLLLLRLLRL](output/polygons/LLRLRRLLLRLLLLLRLLRL.json) | 78 | 13/98 |
| [LLRLRRLLLRLLLLLRRRRL](output/polygons/LLRLRRLLLRLLLLLRRRRL.json) | 2 | 1/7 |
| [LLRLRRLLLRLLLLRRRRLL](output/polygons/LLRLRRLLLRLLLLRRRRLL.json) | 12 | 5/37 |

The first case is instructive. The search allowed repeated strings of up to 512 reads. One required string has length 624. Increasing the search limit to 2,048 recovered a schedule starting at move 608,405. Its initial block takes 366,272 moves and each subsequent block takes 136,968 more than the preceding one. The leading area coefficient is 7,098, giving 7,098 / 68,484 = 91/878. This success does not settle the [19-letter case with one fewer L](../README.md#column-area-without-a-repeating-schedule). Its measured clock has a different structure.

The other five 78-column cases include all five original guard stops. The [comparison](output/checks.log) recovers all 341 observed poses at their exact clocks. Samples before the stated entrance use direct simulation. All later samples use the formula. These checks supplement the proof based on [ordered reads and finite reduction](../README.md#why-the-five-schedules-prove-growth). The original graph scores are kept as measured.

## Reproduce

The [summary](output/verified.csv) has one row per certificate. Use a fresh scratch copy of the study with the sibling routes directory preserved.

~~~sh
python3 -B source/check.py
python3 -B source/verify_poly.py output/polygons/*.json | cmp - output/verified.csv
~~~

The certificates need no data from the search. To repeat the search, run the commands below in the same fresh scratch copy.

~~~sh
bash source/build.sh extract
mkdir -p work/sides work/poly2
while read -r word heading limit
do
  work/extract "$word" "$heading" "$limit"
done <targets.txt
python3 -B source/late.py targets.txt
python3 -B source/other2.py targets.txt
head -1 targets.txt > work/one
python3 -B source/large.py work/one
python3 -B source/polygon.py work/poly2/*.json
~~~
