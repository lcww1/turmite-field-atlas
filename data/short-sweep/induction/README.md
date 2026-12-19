# How long can LRL avoid a wide return?

**In every 3,636,021 consecutive moves from blank, LRL reads a nonzero colour after a trip of radius at least seven.** This [boundary and moving-square result](six/) holds for LRLLRL too. The preceding departure can predate the window. [Inspect the first such trip](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/returns/#LRL-first). The result leaves recurrence to a particular cell and unbounded ages open.

[Lean criterion](https://github.com/lcww1/turmite-lean/tree/2857473da3ec147cc7ac5dfd15cba69a73f9355a/studies/radius-induction) · [Exact quiet windows](graph/QUIET.md) · [Radius-six proof](ages/QUIET.md) · [Inspect a blank trip](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/returns/#LRL) · [Register](https://lcww1.github.io/turmite-highway-atlas/open-problems.html#OP-08)

At a departure, the ant reads the old colour, turns, advances the colour and takes one step. Between consecutive departures from a cell the elapsed moves give the age. The largest absolute change in either coordinate from that cell gives the radius. A read qualifies here only when the old colour is nonzero.

## Where the induction stands

A window is **quiet at r** if each nonzero read is within radius r of every position since the last departure from that cell in the window. For its first visit, check all positions since the window began. On a blank walk a failure witnesses a genuine return from beyond r. The same is true for any finite seed once the finitely many first reads of initially painted cells are past.

| Allowed r | Guaranteed radius | Every window of this many reads | What is checked |
|---:|---:|---:|---|
| 0 | 1 | 6 | Exact quiet maximum plus one |
| 1 | 2 | 28 | Exact quiet maximum plus one |
| 2 | 3 | 64 | Exact quiet maximum plus one |
| 3 | 4 | 165 | Exact quiet maximum plus one |
| 4 | 5 | 280 | Exact quiet maximum plus one |
| 5 | 6 | 105,850 | Upper bound from induction on the window diameter |
| 6 | 7 | 3,636,021 | [Parity at entry, boundary reversals and moving charges](six/) |

Exact maxima allow an arbitrary initial pattern. Each has an [attaining finite seed](graph/quiet.py). The final two bounds need not be sharp. For each threshold the first returns also occur arbitrarily late outside any fixed finite set of base cells. In a translating tail each fixed site is eventually left behind. In a non-translating walk the [general excursion theorem](https://github.com/lcww1/turmite-lean/tree/2857473da3ec147cc7ac5dfd15cba69a73f9355a/studies/return-excursions) supplies that conclusion.

The [Lean checker](https://github.com/lcww1/turmite-lean/blob/2857473da3ec147cc7ac5dfd15cba69a73f9355a/studies/radius-induction/Search.lean) proves the last-entry method and verifies the barrier through r = 3. It gives infinitely many first returns of radius at least four. The time windows and the higher radii have separate mathematical arguments and executable checks outside Lean.

## Why one entrance is enough

A uniform late radius bound would imply eventual translation. Take the last crossing of any sufficiently distant line transverse to the drift. Rotate so the crossing goes from (−1,0) to (0,0). Until a nonzero read violates the radius condition, prior paint can matter only within r of both positions. The entire relevant initial seed lies in 0 ≤ x < r, −r ≤ y ≤ r. Allow every assignment there. There is no need to determine which exterior paths could have created it.

[Two independent searches](entrance/) find no such infinite entrance at r = 5. They agree on 8,104,645,420 binary branches, 3,238,495,146 exits and 4,866,150,275 stops. The greatest reached depth is 13 and the latest query is at clock 536. Applying the same argument to the last crossing before an arbitrary endpoint bounds the diameter of every quiet interval by 14. [Induction on diameter](ages/QUIET.md) then bounds its duration using [boundary turn counts](lines/BOUNDARY.md) and a signed edge estimate.

This last-entry test strengthens the [earlier fresh half-plane bound](../excursions/radius/). Crossing 14 new columns forces a radius-six read in those columns, even if the earlier excursion leaves the band. The older radius-four result in seven columns still holds.

At r = 6 the [two checks](six/) restrict the initial colours by a conserved face parity. Lean proves that this restriction preserves the finite-seed test for all r. The external searches give maximum depth 15. The argument for a window starting anywhere needs one more step. Erase paint beyond distance six in the chosen direction at the start of the segment, where every first read has to be zero. This puts the initial parity defect behind the cut. A quiet interval now has diameter at most 22. [Counting turns at confirmed reversals](six/zigzag/) gives at most 2,640 shifts of the seven-by-seven square. [Summing charges while it moves](six/moving/) gives the duration bound.

## The open step

A hypothetical translating finite seed with all late nonzero returns bounded by seven must attain **exactly seven** in every sufficiently late window of 3,636,021 moves. At each sufficiently distant last entry it needs [at least 16 earlier writes in six columns and five rows](seven/). The cap also forces [20 exits across each fresh cut](seven/renewal/slab/entries20/) and a period of at least 82 moves per column of net drift. Even between last entries the walk must [reuse ten earlier writes in every 832 late departures](seven/clock/). [Successive crossings](seven/renewal/) must supply at least 7D + ⌈D/13⌉ useful writes per period advancing D columns. [Long-lived replacements](seven/renewal/upper/) can supply at most 6D of those writes. At least 14D/13 must be read within four crossings. At constant stock 16, [at least 59D/13 must be read within two](seven/renewal/upper/short/). These conditions leave the cap open.

* [Moving squares](graph/) reduce the question at every radius to cycles with a check for future reads of discarded nonzero cells. At r = 4 all 17,433,922,005 states lead to just eight cycles. The one with nonzero drift [fails at read 64](graph/#why-the-apparent-116-move-translation-fails). The outer row and column describe exactly what must be restored on a reversal to invalidate a smaller-radius calculation.
* [Ring crossings](graph/RINGS.md) bound the number of long trips from one centre that can be made without an old nonzero read at the intervening ring. [Signed edge sums](ages/) bound the age of a first return in terms of its radius at every scale.
* [Diagonal constraints](diagonal/) exclude unit diagonal drift for LRL, LRLL and their powers, at every period. The [16 forced frontier returns](../excursions/returns/) give P ≥ 66 max(|dx|, |dy|) for LRL. In an even period the components have the parity of P/2. Thus LRL needs P ≥ 132 when P is divisible by four, and P ≥ 198 when P is two modulo four. The latter requires some component of magnitude at least three. For LRLL the corresponding bounds are 116 and 174.
* A [repeatable band](diagonal/BAND.md) shows the limitation of counting frontier crossings alone. Unbounded ages in a family of constructed finite tapes do not establish unbounded ages on one blank tape.

## Audit

Run `python3 -B verify.py` from this directory for the quick checks. The component directories give full recomputation commands, including the expensive radius-five search and the independent graph enumeration. The two cap-six searches ran across the M2, M5 Pro and Ryzen. The two full cap-five entrance searches ran on the M5 Pro. The M2 and Ryzen also checked smaller cases. The Ryzen reproduced 63 selected radius-five subtrees under undefined-behaviour checks (job indices divisible by 67, plus 4095). The two Mac and Ryzen replays also agree on the diagonal tests. [Lean rebuild instructions](https://github.com/lcww1/turmite-lean/tree/2857473da3ec147cc7ac5dfd15cba69a73f9355a/studies/radius-induction) include the source and axiom report.
