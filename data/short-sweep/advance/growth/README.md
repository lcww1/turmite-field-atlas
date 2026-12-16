# Five more expanding walks and an irregular clock

The [19-letter test](../routes/README.md) left six blank starts without highway certificates. Five now have expanding schedules. A sixth has a regular rule for area at new columns, confirmed through column 30,000. Its traversal times resist the same description.

| Word from a blank grid | Block width | Limiting area per move |
|---|---:|---:|
| [LLRLRRLLLRLLLLLLLRR](output/polygons/LLRLRRLLLRLLLLLLLRR.json) | 78 | 13/98 |
| [LLRLRRLLLRLLLLLLRLL](output/polygons/LLRLRRLLLRLLLLLLRLL.json) | 78 | 13/98 |
| [LLRLRRLLLRLLLLLLRRL](output/polygons/LLRLRRLLLRLLLLLLRRL.json) | 78 | 13/98 |
| [LLRLRRLLLRLLLLRLRLL](output/polygons/LLRLRRLLLRLLLLRLRLL.json) | 78 | 13/98 |
| [LLRLRRLLLRLLLLRRLLL](output/polygons/LLRLRRLLLRLLLLRRLLL.json) | 6 | 3/20 |
| [LLRLRRLLLRLLLLLLLLL](output/entries.csv.gz) | Open | Unknown |

The four 78-column cases had stopped at a coordinate guard in the original survey. The wider replays reached four billion moves. Every available position and heading agrees with the arithmetic prediction, including each original guard stop. There are [214 checks](output/checks.log). No alignment was fitted. The two finite cohorts and both frozen graph scores are unchanged.

The [20-letter follow-up](twenty/README.md) resolves all eight remaining starts in its own panel. In particular, adding one further L to the 19-letter outlier produces a provable 78-column schedule.

## Why the five schedules prove growth

The [checker](source/verify_poly.py) extends the earlier integer schedule checker to words and digit values of length 19. A proposed block specifies a list of read-colour strings. Alternate entries occur once or are repeated n times in block n. Motion is reconstructed from the literal word. Every block translates a fixed nonzero distance. Its duration is F + nJ, with both F and J positive. In the four longer schedules J is 15,288. In the shorter one it is 480.

A site outside a finite square has an ordered list of visits obtained from a site nearer the origin by translation. The [geometry checker](source/polygon.py) verifies the translations on sectors covering each of the four sides. It checks the lattice residues, order comparisons, extent of the regions and decrease towards the square. The verifier replays every interior visit, including the transient from the blank grid. The transfer preserves every earlier read on the same cell, hence its colour. Induction on time then gives the physical path. The [results](output/verified.csv) include the reduction radius, last necessary block and finite read counts.

The displacement at block starts grows linearly in n while time grows quadratically. This excludes any eventual translated path of fixed period. Counting the union of the scaled triangular regions gives a leading area coefficient of 1,014 or 36 in n². Dividing by J/2 gives the rates in the table. These are computer-assisted integer proofs. The new Lean proof for the nine-letter walk is separate.

## Column area without a repeating schedule

For `LLRLRRLLLRLLLLLLLLL` use a half-turn of the coordinate frame. Thus x increases westwards in the original grid. Let A(x) be the number of sites visited on **first arrival** at the new column x, counting the arriving head. In the original four-billion-move record all columns from 123 to 19,923 have y = 41 − x. The increment from x to x+1 is 2x − 21 for odd x and 2x − 28 for even x. With m = x − 123 this gives

$$A(x) = 29{,}797 + m(x+122) - 21\lceil m/2\rceil - 28\lfloor m/2\rfloor.$$

[Predictions](planned.md) and [hashes](lock.sha256) preceded the second simulation. A transposed scalar implementation replayed the blank walk in the original orientation. It checked the full overlap and all 10,077 new entries. At move **8,954,511,951** it arrived at column 30,000 with y = −29,959 and exactly **899,252,808** visited sites, as predicted for that column. The predicted quantities were position, heading and area. The arrival time was measured.

Write d(x) for the duration from first reaching x to first reaching x+1. For a proposed repeating block of width q whose durations are affine on each residue, d(x) − 2d(x−q) + d(x−2q) must vanish once all three columns lie in the schedule. No q from 1 to 9,900 passed all of the final 100 tests. A later entrance, wider block or different mechanism remains possible. The area formula is a finite observation. Its accuracy in space gives no limit in physical time without control of these durations.

## Reproduce

Use a fresh scratch copy, leaving the sibling routes folder in place. Python 3.11 or newer suffices for the arithmetic. The native build uses C++17, zstd and zlib with Homebrew paths. The first two commands only check the included evidence. The full polygon check visits millions of entries. The native simulations are optional and use the independent formulas fixed before the follow-up.

~~~sh
shasum -a 256 -c lock.sha256
python3 -B source/check.py
python3 -B source/verify_poly.py output/polygons/*.json | cmp - output/verified.csv
bash source/build.sh scan continue extract
work/scan | gzip -nc > work/new-columns.csv.gz
work/continue | gzip -nc > work/new-entries.csv.gz
cmp <(gzip -dc work/new-columns.csv.gz) <(gzip -dc output/columns.csv.gz)
cmp <(gzip -dc work/new-entries.csv.gz) <(gzip -dc output/entries.csv.gz)
~~~

For the search, create `work/sides` and `work/poly2`. Run `work/extract WORD HEADING LIMIT` for each row of [targets.txt](targets.txt). Use `python3 -B source/late.py targets.txt` followed by `python3 -B source/other2.py targets.txt` to obtain the shorter entrance where available. Then run `python3 -B source/polygon.py work/poly2/*.json`. A search hit still has to pass the verifier.
