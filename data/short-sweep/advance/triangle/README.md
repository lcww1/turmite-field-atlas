# The expanding triangle of LLRLRRLLL

**From a blank grid the nine-letter walk grows forever, with limiting discovery rate 3/20 and bounding-box fill 1/2.** It never becomes a highway. The Lean proof starts at the origin facing north. It also gives the exact order and clocks of all side changes from move 580,451.

There is a second result about **prepared grids**. A single finite pattern of **26,188 painted cells** gives exactly the same growing triangle for every nonempty palette whose cyclic repetition begins with `LLRLRRLLL`. This includes the seven- and eight-letter palettes `LLRLRRL` and `LLRLRRLL`. These palettes also admit infinitely many highway periods with other prepared grids. The [earlier Atlas records](examples/earlier.csv) give blank highways of periods 296 and 436 respectively for those two shorter words. The common pattern changes both outcomes.

[Blank-start theorems](Results.lean) · [Prepared-start family and seeds](family/README.md) · [Method](METHOD.md) · [Check or extend the computations](REPRODUCE.md)

![Two growing triangles cut by an eastern vertical sweep and two oblique returns. The first side to advance in each column is north, then south, then east.](triangle.png)

[Vector figure](triangle.svg) · [Side clocks](events.csv) · [Exact physical queries](queries.csv) · [Query declarations](generated/Snapshots.lean)

## What the theorem measures

At each move read the old colour at the head. Replace it with the next colour modulo the palette length, turn a quarter-turn left or right according to the old colour and advance one cell. The first departure from each fresh cell reads colour 0. The lattice has no boundary.

Let $A(t)$ count the distinct head positions from time 0 through time $t$. This includes the origin and the terminal head, even at a cell whose current colour is zero. The box uses inclusive dimensions. Positive x is east and positive y is north.

For every integer $k\ge0$, set

$$t_k=500\,195+19\,104k+240k^2.$$

At that clock the blank walk is at $(238+6k,-239-6k)$ facing east. Its visited area is

$$A(t_k)=66\,722+2\,991k+36k^2.$$

Block $k$ therefore lasts $19\,344+480k$ moves and adds exactly $3\,027+72k$ sites. The ratio of leading coefficients gives $36/240=3/20$. [Growth.lean](Growth.lean) bounds both errors between consecutive joins, so the limit holds at **every physical time**. The eastward advance remains six cells per block. The growing block duration rules out every eventual translation, including zero drift.

## A solid region and the exact box

For $t_k\le t<t_{k+1}$ the walk has visited every lattice point in

$$232\le x\le237+6k,\qquad -x-2\le y\le x-26.$$

All its visited sites lie within $-43\le x\le251+6k$ and $-x-291\le y\le x+274$. Both triangles have the same limiting shape after scaling by $6k$ about the origin. These containments concern visited history, independent of the colours currently visible. The short irregular protrusion near the origin is part of the earlier history. [Bounds.lean](Bounds.lean) proves the two inclusions.

At $t_k$ for $k\ge4$ the exact inclusive box is

$$[-43,238+6k]\times[-239-6k,211+6k].$$

It measures $282+6k$ by $451+12k$. At every time from $t_4=580\,451$ onward, the height is between 101 and 125 cells short of twice the width. The limiting fill follows from the leading area and box coefficients, $36/72=1/2$. [Fill.lean](Fill.lean) proves the all-time limit.

Each block adds six columns. In each column the north side advances by one, then the south side advances by one, then the east side advances by one. The last of these steps opens the following column. The west side stays at −43. For example, the first three extensions in block $k$ are at offsets $1\,809+48k$, $3\,241+88k$ and $3\,398+88k$ from $t_k$. [The complete box law](generated/RecordLaw.lean) partitions every block from $k=4$ into 18 intervals.

## Direct access to late observations

An observation requires locating the block, the finite piece, the copy number and the offset within that piece. The check can skip complete copies by the translation theorem. It replays at most one short piece for the remaining offset. The following examples are separate Lean statements.

| Moves | Sites visited | Position | Heading |
|---:|---:|---|---|
| $10^9$ | 150,244,734 | (9,898, −5,316) | South |
| $4\times10^9$ | 600,511,834 | (22,830, 19,492) | South |
| $10^{11}$ | 15,002,605,815 | (122,472, 87,248) | North |
| $10^{12}$ | 150,008,216,231 | (387,296, 143,818) | South |
| $10^{18}$ | 150,000,008,233,392,754 | (283,400,404, 75,604,532) | South |

The [28 certified queries](queries.csv) include all 20 [earlier physically simulated samples](history.csv), as well as examples at $10^{50}$ and $10^{100}$. The earlier samples agree exactly on area, position, heading, width, height and all four edges. At one trillion moves the box is $[-43,387\,297]\times[-387\,298,387\,270]$. This later result is a mathematical projection from the certified dynamics.

To obtain another projected sample, run the following with Python 3.11 or newer from this folder.

~~~sh
python3 -B query.py 580451 4000000000 1000000000000
~~~

The utility accepts any decimal move count at least 580,451. It computes the corresponding values in Python. The [reproduction guide](REPRODUCE.md) explains how to request kernel verification for additional clocks.

## Evidence

The earlier calculation inferred a rule for six columns and checked a large rectangle of ordered visits. The present argument uses a different induction. It transports one concrete block, including its first departures, across moving strips. The [shared physical model](Motion.lean) and [period obstruction](BlockClock.lean) connect it to the earlier reduction. No simulation checkpoint is taken as a hypothesis.

The kernel checked the [literal blank entrance](generated/Entrance.lean), [block transport](generated/Columns.lean), [finite closure](generated/Comparison.lean), [prepared palette transfer](family/Family.lean) and [common seed](family/Shared.lean). The [module log](checks/verified.csv) records a separate Lean 4.34.1 replay of every module. The source of each proof, including the generated declarations, can be reconstructed locally.
