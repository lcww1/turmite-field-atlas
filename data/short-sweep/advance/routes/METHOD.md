# From a travelling word to a period theorem

[Overview](README.md) · [Run the checks](REPLAY.md)

## Evidence and coordinates

There are three separate operations here.

1. The blank-grid checker starts at the north-facing origin and tests a candidate period, displacement and clock. Its result concerns the infinite future of **that blank run**.
2. A construction describes a finite set of departures in one period. A valid construction implies a perpetual walk from a finite painted seed. The Lean proofs concern **these prepared starts**.
3. To associate a construction with a blank run we require the same chronological turns and old read colours up to one common forward cyclic cut. A coordinate rotation converts the recorded drift to the proof direction. Rule phase stays fixed. This comparison is an executable test.

Write $h=x+y$ with east and north positive. A diagonal translation by $(-s,s)$ preserves height. We use $s=2$ or $4$ and a south-facing origin. On a given height, departures split into lanes by $x\bmod s$. Each lane consists of an ordered list of $(x,t)$ pairs, sorted first by coordinate, then by the clock within the period. The old colour at a departure is its zero-based rank in this list modulo the palette length. Indeed, the earlier translated copies that reached its site correspond exactly to smaller departure coordinates in that lane. Equal coordinates give the chronological order within the current copy.

For each site between the least and greatest departure coordinate of its lane, paint the number of strictly smaller departure coordinates modulo the palette length. All other sites begin at zero. This finite board implements the virtual past wherever the ant can read it. Induction on the moves proves the proposed decisions and repeats the same old colours indefinitely. The examples in [seeds](seeds/) rotate this construction by a half turn to face north.

## How the row graph works

List the departures on each height in chronological order. An interface between adjacent heights records all crossings, specifying coordinates, heading and order. The rows are interleaved in physical time. A row cost counts departures, irrespective of when they occur. Joining matching interfaces recovers one chronological walk by interleaving their excursions.

In a movable row, crossings are assigned to left and right groups separated by a nonnegative gap parameter $z$. Each edge has a source and target interface, a required input $a$, an output $b$, a horizontal shift, a flag and a list of departures. A fixed edge accepts only $z=a$. A movable edge accepts any $z\ge a$, translating its right group by $z-a$. Its new gap is $z-a+b$. Checking both possible parity shifts and strict separation of the groups establishes the sorted read condition for all allowed gaps at drift two. The proof checks the actual boundary requests and their order as well.

The old 157 edges are in [the input bank](inputs/bank.json). Vertex 1 with gap zero follows the three ground departures. Vertex 0 with gap zero closes the walk. The recurrence for the number $N$ of paths sums $N(v,z-a+b,p-c)$ over eligible outgoing edges, where $c$ is the row cost. At vertex 0 only a zero gap and zero budget count. The initial query is $N(1,0,P-3)$. All costs are positive. The constructor uses this recurrence backward to choose a rank. [The independent forward check](gain.py) propagates integer counts in increasing physical cost and discards each completed layer.

The graphs used for period counts have distinct row labels among simultaneously legal edges out of the same state. Following one path from the fixed initial state therefore gives a recoverable row code. In the proof frame the ground departure coordinates are $0,0,1$. A shorter eventual translation of a two-unit walk would have to be a one-unit displacement after half the period. The odd number of ground departures rules it out. The fixed ground list also prohibits an internal cyclic cut between two normalized constructions. Thus distinct path codes give distinct orders modulo cyclic cutting. The more specialised binary switches need separation at their branching choices only.

### The 424 and 552 endings

[model.py](model.py) appends the last ten rows of the 424 record at interface 9, gap 8. Their 149 departures close the graph. The 552 ending starts at interface 32, gap 10, and uses twelve rows totalling 181. The old edges numbered 69 and 70 have costs 16 each and lead through interface 33 to interface 9, reducing gap 10 to 8. This gives a cost-preserving injection from all old prefixes reaching the second guard into the first ending construction, on the appropriate different palette.

At 424 the nine-decision count is 686. The first guard adds 42 paths and the second adds 40. At 552 both add 1,138 to 19,274. At 808 both add 907,926 to 15,910,709. These are independent calculations for the two openings. The shortest literal palettes supplying the required 16 decisions have lengths 15 and 14 respectively.

### Returning from the 908 route

The first enlargement retains the earlier graph and adds 29 edges. The entrance to 518 can come from any of twelve interfaces, including 77 as observed at period 908. The four-row cycle $522\to523\to524\to525\to522$ costs 80 and consumes four units of separation. The nine-row finish at 523 accepts gap one.

The next enlargement lets a return reach an older interface again. Splitting the 47th, 48th and 49th rows of the normalized 908 record at abscissas 23, 24 and 25 yields three additional crossing patterns. The four edges $523\to907\to908\to909\to31$ cost $22+19+14+14=69$ and reduce the gap by three overall. The guard must hold at every row. [link.py](link.py) recovers these edges and [Joined.lean](lean/Joined.lean) verifies the enlarged 190-edge graph under the 14-decision opening.

The resulting construction reaches periods 852 and 932 in residues 20 and 36 modulo 64. The support through 1,280 appears in [counts.csv](data/counts.csv). The [figure](periods.png) uses the `base`, `third` and `joined` columns in that order. This finite calculation locates a candidate threshold. The following argument proves coverage beyond the search range.

## Why four divides the period

For a pose with abscissa $x$ define

$$\phi=2x-\mathbf 1_{\rm horizontal}\pmod4.$$

A quarter turn changes the direction axis. A horizontal move contributes $+2$ or $-2$ to $2x$ and sets the indicator to one. A vertical move resets the indicator. Either step increments $\phi$ by one modulo four. A translation by $(-2,2)$ preserving heading preserves $\phi$, so $4\mid P$. [Parity.lean](lean/Parity.lean) proves necessity and combines it with the constructions below.

## Why all sufficiently large multiples occur

[The 32 layouts](data/layouts.csv) supply representatives $r=872,876,\ldots,996$. A short or long initial part reaches interface 4, gap one. Each outward pair costs 32 and adds three units to the separation, with two representations of the resulting boundary. Each layout uses $k\ge7$ outward pairs and forces the last representation to be 16. A bridge of movable rows reaches state 60 with a gap of at least two. The chosen ending can finish from either 60 or 76 at that gap.

For $P=r+128q$, append $q$ extra outward pairs before the bridge. The bridge passes the extra $3q$ units of separation unchanged. Add $3q$ two-row returns beyond it, each consuming one gap, costing 32 and admitting either of the two boundary representations. The net extra cost is $32q+96q=128q$. The $k+q-1$ outward and $3q$ return choices give

$$2^{k-1+4q}\ge64\cdot16^q$$

distinct cyclic orders. The proof uses [Power](lean/Power.lean), [Layouts](lean/Layouts.lean), [Cofinite](lean/Cofinite.lean) and [Parity](lean/Parity.lean). It supplies existence and a lower bound for every eligible period. It makes no claim of impossibility below 872.

## Weighted returns

This stronger bound is a mathematical argument with exact integer verification in [gain.py](gain.py). Its finite input graph has the independent Lean validity and distinctness proofs. The weighted inequality itself has not been formalised in Lean.

### A smaller graph of return paths

Compress each movable path up to its next visit to a control. Use $B$ for 60 or 76, $Q$ for 30, $D$ for 9 and $H$ for 522. Both $B$ labels have the same list of destination choices and costs. Keep the destination label when the path returns to $B$. The table gives each block's move cost $c$ and gap consumption $d$. An entry “twice” distinguishes the two possible $B$ outputs.

| From | To $B$ | To $Q$ | To $D$ | To $H$ |
|---|---|---|---|---|
| $B$ | (32, 1) twice | (32, 1) | — | (127, 5) |
| $Q$ | (64, 4) twice | (64, 4) | (62, 5) | — |
| $D$ | (66, 5) twice | (66, 5) | (64, 6) | — |
| $H$ | (137, 7) twice | (137, 7) | (135, 8) | (80, 4) |

All these blocks can be used when the gap remaining at their output is at least seven. This follows by accumulating the guards of their constituent rows. Each consumes positive separation, so paths planned backwards from a final gap of seven are valid.

Let $(h_B,h_Q,h_D,h_H)=(0,0,6,3)$. Assign a delay to the arrow $u\to v$ by

$$m=(3c+32d-h_u+h_v)/8.$$

Each delay is an integer in $[16,83]$. If a path from $u$ to $B$ has move cost $C$, total gap consumption $D_0$ and total delay $J$, then

$$3C+32D_0=8J+h_u,\qquad D_0\equiv J\pmod3.$$

Let $F_u(J)$ sum $2^{\lfloor D_0/3\rfloor}$ over such labelled paths. Set $F_B(0)=1$, all other zero-delay values to zero and all negative indices to zero. The residue of the remaining consumption after the first arrow is $(J-m)\bmod3$. Thus for $J>0$

$$F_u(J)=\sum_{u\to v}2^{\lfloor(d+((J-m)\bmod3))/3\rfloor}\,F_v(J-m).$$

### From the weights to actual orders

There are two base costs $b=296$ for $P\equiv0\bmod8$ and $b=388$ for $P\equiv4\bmod8$. Use a 45-move initial part, two fixed outward pairs costing 64, a movable bridge of 40 or 132 moves, then a 147-move fixed ending from either $B$ label at gap seven. Insert a return path **before** this ending, starting at 60 and returning to either $B$ label. Set $J=3(P-b)/8$. The path consumes a multiple $D_0$ of three. Insert $D_0/3$ additional outward pairs before the two fixed pairs, each with two choices. They enlarge the gap just enough. Their cost plus the return cost is

$$32D_0/3+C=8J/3=P-b.$$

The longer initial part uses 93 moves, shifting the delay by 18. Hence $S_u(J)=F_u(J)+F_u(J-18)$ gives the lower bound $S_B(J)$ on orders at period $P$. The two initial parts are distinct. The first edge of each bridge distinguishes it from both possible outward pairs. The return arrows are decoded at successive control visits until only the 147-move ending remains. Together with graph distinctness, this proves that the weights count different orders. The `Returns.select` routine decodes such a rank directly.

### Integer induction

Take $\alpha=10725835/10^7$. In row order $B,Q,D,H$ and column order $J\bmod3=0,1,2$, set

$$
X=\begin{pmatrix}
10000000&7937005&6299605\\
4312022&3422454&2716403\\
4104874&3258040&2585908\\
623485&494861&392771
\end{pmatrix}.
$$

For each of the twelve entries, `Returns.verify` checks by clearing denominators that

$$
\sum_{u\to v}2^{\lfloor(d+((i-m)\bmod3))/3\rfloor}
X_{v,(i-m)\bmod3}\,\alpha^{-m} > X_{u,i}.
$$

The same program computes the 332 base inequalities for $2000\le J\le2082$ and all four controls,

$$10^7 S_u(J)\ge X_{u,J\bmod3}\,\alpha^{J-120}.$$

The maximum delay is 83. Since $S$ obeys the same recurrence beyond the initial shifts, these inequalities hold for every $J\ge2000$ by induction. For multiples of four $P\ge5724$, the selected $J$ is at least 2,000 and divisible by three. Consequently $S_B(J)\ge\alpha^{J-120}$. Using $b\le388$ gives

$$J-120\ge 3(P-872)/8+61.$$

Exact powers give $\alpha^{61}>64$ and $\alpha^{24}>5.3746$. For the remaining 1,213 periods from 872 through 5,720 the program uses direct counts $N_P$ in the full joined graph. With $k=(P-872)/4$ it checks $N_P^{16}\cdot10000^k\ge64^{16}\cdot53746^k$. This proves, over the whole stated range,

$$N_P\ge\left\lceil64\cdot5.3746^{(P-872)/64}\right\rceil.$$

## What the fresh misses reveal

### Two-lane pairs

The 372 and 1,092 records contain recurring crossing patterns. [forty.py](forty.py) enumerates the allowed rows between the observed exact interfaces and verifies each. The 40-move pair offers both outputs from both input states. Two possible foundations differ by 48 moves. The initial and final branches together give eight choices before the $n$ binary decisions. [Forty.lean](lean/Forty.lean) proves the two series.

The 588 record has six of the same pairs. Its new start and ending cost 182 and 166, with one compulsory 40-move pair yielding the base 388. For 808, add 12 to abscissas at least two in each switch row. The fixed initial and final costs are 306 and 462, with one compulsory pair. The extra pairs are again free binary choices. [Bridge.lean](lean/Bridge.lean) checks each family's literal row requests under the relevant palette, including the two ending choices.

At $388+40\cdot12=868$ the first of these series supplies 4,096 orders. Its opening agrees with the 14-decision graph through colour 13. Fifteen explicit paths cover 808 through 864 in steps of four. [Earlier.lean](lean/Earlier.lean) combines these with the spectrum above 868. The resulting threshold 808 is sufficient for the 16-decision opening ending in `RR`.

### Four-lane pairs

To double a row, append a copy of each departure displaced by $(-2,+2)$ at the same height. The four-lane case at 1,584 uses the original pair and the case at 2,236 first moves the right cluster six cells farther east. These constructions require new starting and ending rows. The doubled pair works because the full four-residue read scripts and both neighbouring interfaces check. Naively doubling a whole highway would produce a nonminimal period.

| Blank case | Fixed initial rows and cost | Free 80-move pairs observed | Last pair | Fixed closing rows and cost |
|---:|---|---:|---|---|
| 1,584 | 10 rows, 364 | 6 | Ends at state 1 | 19 rows, 660 |
| 2,236 | 14 rows, 484 | 4 | Ends at state 0 | 33 rows, 1,352 |

The first closing row has 47 departures. A shorter eventual positional translation with the same average velocity would have length one quarter, one half or three quarters of the period. Each would force the height sequence to repeat at half the period. That would give an even number of departures on every height. The 47-departure row excludes this.

The floor has six departures. Suppose two normalized orders were the same after an internal forward cut. The cut must start on the floor, since the displacement fixes the orientation and the minimum height is shared. Re-cutting shifts each earlier departure by four units in abscissa. Comparing sums of abscissas of the common floor and the common 47-departure row gives $6x=-4a$ and $47x=-4b$, where $x$ is the abscissa of the cut and $a,b$ count preceding visits. This forces $4\mid x$, so $a$ is zero or six. An internal cut starting on the floor has $1\le a\le5$, a contradiction. The distinct pair sequences are therefore distinct cyclic orders. The proof is in [FCyclic](fourlean/FCyclic.lean) and [GCyclic](longlean/GCyclic.lean). A raw trace can admit multiple floor alignments before the 47-departure row is fixed. The match at 2,236 uses offset 665.

### Other routes

For the 19-letter misses, [extras.py](extras.py) uses the following additional rows. The 480 order goes from 76 through seven new interfaces to 522. The 484 order reaches 522 from 519 through two new interfaces and ends with a different 104-move finish from 523. The 532 order uses the same finish shifted by four columns, with a fixed connection to the repeatable pair. The 376 order needs a separate ending at interface 37 with gap two.

For the 20-letter misses, [verify.py](verify.py) supplies fixed final blocks for 360 and 568. These start at interface 61 with gap five and interface 16 with gap six, respectively. Both the 568 and 592 routes share their last fourteen rows with 484 up to translation. The 592 order enters 518 from 35 and takes the alternative 104-move ending. Its earlier exclusion was a restriction of the classifier. The closing block itself needs only thirteen decisions. These specific recognitions use executable row and replay checks, outside the Lean family counts.

