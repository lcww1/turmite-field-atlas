# The 32 open prefix cases through length 16

These are the 32 starts in the earlier prefix study that were still listed as finite observations by the Highway Atlas. Each repeated rule begins with the decisions LLRLRRLLL. All start on blank grids facing north. They belong to the 65,535-word coverage table, outside the 236 short words through length eight.

[Coverage results](output/blank.csv) · [All 31 expanding schedules](output/polygons/) · [Checked rates](output/validated.csv) · [The later study](../advance/)

**One highway.** For LLRLRRLLLLLLLLLR the first translated position occurs at move 242,031,893. The pose and read colour join one step later. Every 232 moves, the path moves two east and two south and visits 37 new sites. The [independent replay](source/certificate.cpp) starts from blank, proves forward agreement on the rays in the direction of translation and excludes smaller position periods. The verification clock of 245,705,984 is later than the onset. The [certificate](output/LLRLRRLLLLLLLLLR.proof) records both clocks, the turns and the read history.

**Thirty-one expanding paths.** Each [schedule](output/polygons/) specifies an initial path and blocks of repeated reads. The block displacement is fixed and nonzero. Its duration grows linearly with the block number. The [checker](source/verify_poly.py) verifies the finite core and [ordered visits at translated sites](source/polygon.py) in the exterior sectors. This reduces infinitely many colour reads to finitely many comparisons. At block boundaries, displacement grows linearly while time grows quadratically. This rules out every eventual fixed-period translation. The [nine-letter triangle](../advance/triangle/) now has a separate Lean proof. The other 30 here are computer-assisted integer arguments.

Both tables preserve the corresponding rows of the earlier survey through length 18. The delivered model files and independent checkers are unchanged. To reproduce the physical and arithmetic checks, run from this directory with assertions on, Python 3.11 or newer and a C++17 compiler.

~~~sh
shasum -a 256 -c SHA256SUMS
python3 -B source/verify_poly.py output/polygons/*.json | cmp - output/validated.csv
mkdir -p work
c++ -O3 -std=c++17 source/certificate.cpp -o work/check-prefix-232
work/check-prefix-232 LLRLRRLLLLLLLLLR 245705984 232 2 -2 | cmp - output/LLRLRRLLLLLLLLLR.proof
~~~
