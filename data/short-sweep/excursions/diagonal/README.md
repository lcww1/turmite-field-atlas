# Necessary width for a diagonal escape

**None of the nine target roots can eventually stay in a diagonal strip of width nine or less. LRL cannot even stay in one of width eleven.** This holds from blank and from any finite paint. It applies to every positive literal power by colour projection.

Width is the span (maximum minus minimum) of x+y or of x−y on physical head sites. For a translating tail with diagonal displacement, choose the transverse coordinate perpendicular to the displacement. Its span over a complete period is the tail's width. There is no bound on onset or period in this exclusion. Wider diagonal tails, other directions and recurrence remain open.

[Geometric proof and a rule-independent two-row test](PROOF.md) · [Rolling checker](strip.cpp) · [Stage counts](steps.csv) · [Blank control certificates](controls.py)

| Rule | Rows of faces excluded | Minimum head width | First empty stage |
|---|---:|---:|---:|
| LLLRR | 4 | 10 | 6 |
| LLRRL | 4 | 10 | 6 |
| LLRRR | 4 | 10 | 14 |
| LRRLL | 4 | 10 | 8 |
| LRRRL | 4 | 10 | 5 |
| LRL | 5 | 12 | 20 |
| LRR | 4 | 10 | 7 |
| LRLL | 4 | 10 | 9 |
| LRRR | 4 | 10 | 8 |

These are lower bounds. For comparison, LLR and LLLR really do escape in strips of width four. The two-row test in [PROOF.md](PROOF.md) gives a hand proof of width at least six for all nine targets and identifies a necessary condition on **any** mixed L-initial word. The stronger table uses finite enumeration.

## Why the finite test suffices

Use the left faces and E,U,W,D convention in [PROOF.md](PROOF.md). If the physical head stays in a diagonal strip of width at most 2h+1, sufficiently far east all attached faces belong to at most h rows. Any unused rows can be added to reach h. The mixed-word escape theorem lets us choose an unbounded longitudinal direction as east, even if the walk repeatedly retreats west.

Number columns of faces so the starting cut separates −1 and 0. Put it far enough east that column −1, its west neighbours and the entire region ahead are initially unpainted and untouched by the finite prefix before confinement. In particular confinement already applies **before** the first approach to column −1. No face can enter the chosen rows in this region through a top or bottom wall. The U gates of the top row and the D gates of the bottom row admit at most m tests each, where m counts initial Ls. The next test would cross the wall.

A record advance is the first entry into a new easternmost column. Before it, the new column has untouched gates apart from its west side, whose shared gates may already have been tested. An unbounded eastern projection requires infinitely many such advances.

### States and allowed moves

Initially retain one fresh column immediately east of the cut. Store all gate colours on retained columns, including both horizontal boundaries, with one value per shared gate. Also retain the spent allowances of the bottom D and top U gates of the adjacent omitted column. Each starts at zero. The omission relaxes the walk in the following precise way.

* With the head to the west, allow a test of **any** west cut gate from that side. A test from the bottom exterior face must be preceded by its D miss, so spend one unit first. An L on a test from the top exterior face must be followed by its U miss, so spend one unit on that outcome.
* An R from the omitted side puts the head in the retained column with next test D. Simulate exactly until transfer out of the panel. An R through a top or bottom wall invalidates the branch. A westward exit returns control to the omitted side. If through the top row it requires an immediate U miss there, charged before further choices.
* After a westward exit the next cut test may occur arbitrarily late. We impose no other restriction on the omitted motion. When a charge reaches the allowance the next required charge is forbidden. Each charge is forced by a distinct actual wall miss. Forgetting other misses can only increase the allowed choices.

When west of the cut, the finite set of stored colours and allowances determines every allowed next test. Exhausting these states with a queue covers an arbitrary number of returns from the omitted region. Repeated states merge by exact array equality. The internal step guard aborts the checker on overrun. It cannot discard a branch as impossible.

### Crossing the eastern edge

A transfer out to the east records the arrival row and appends a fresh column, retaining the east boundary as its west side. The next test is D. The checker either keeps the whole enlarged panel or discards the westernmost column and takes that column's actual bottom and top wall counts as the new spent allowances. Wall colours equal their counts because a successful transfer through a wall was already rejected. All subsequent choices to the west are again relaxed.

Stage one starts with the fresh panel and the head outside. Each later stage starts from every record produced by the previous stage. By induction every feasible record sequence of a confined walk survives. A zero output therefore excludes unbounded advance. In [steps.csv](steps.csv), `columns` gives the panel width on entry, `idle_states` counts the distinct states awaiting a west-side action, and `grow` records whether the westernmost column was kept. Equal consecutive record sets merely trigger a rerun retaining one additional column. No conclusion is drawn from equality itself. The two positive controls retain possible records for ten stages.

## Reproduce

From this directory with a C++17 compiler and Python 3, use

```sh
sh replay.sh
```

The checker uses one CPU thread. A successful run reproduces every stage count. The independent blank replay in [controls.py](controls.py) verifies the old turn on every forward ray of a proposed block. At offset k copies the read count includes the blank prefix at the translated site, earlier visits within this block and visits in each of the previous k copies. Beyond the x span of the finite data the prefix contributes zero and the sum over prior copies stabilises. Matching the heading and each turn then proves indefinite translation by induction.

| Control | Certified onset | Period | Displacement | x−y |
|---|---:|---:|---|---|
| LLR | 39 | 18 | (−1,−1) | 1 to 5 |
| LLLR | 79 | 52 | (−2,−2) | 1 to 5 |

The controls give valid onsets with no minimality claim. The width table is a computer-assisted argument checked by external code. It has no Lean kernel proof here.
