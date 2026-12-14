# LRLLLLLLLLRL from a blank lattice

*Lean proof supplement · 13 December 2026*

[The final theorem](TkFinal.lean) verifies all **17,582,860 physical moves** to the sufficient entrance and proves the infinite continuation. It also proves the exact number of positive returns to the origin, the limiting area rate and a late transition in the ratio of visited positions to elapsed time. The complete statement is in [Blank12.Result](TkResult.lean).

Start with a head at (0,0) facing north and all cells at colour zero. Move one site at a time. Read the old label, turn right at indices 1 and 10 modulo 12, left otherwise, and increment the departure cell. East and north are positive. This is K = 10 of the same three-phase cyclic family. A(t) counts the distinct head positions at all integer clocks 0 through t, inclusive. Each bounding rectangle includes the terminal head.

## Theorems from blank

The first arrival at y = 44 occurs at T = 17,582,860, with 7,725 visited sites. The head faces north at (−40,44). This is a sufficient entrance for the two-lap induction. Earlier rows can satisfy its clock and area formulas even when a particular earlier block fails to close.

For every northern height y ≥ 40 let p = y mod 2. The first arrival there satisfies

| Quantity | Exact value |
|---|---|
| Clock | 16y² − 26y + 17,553,028 − 4p |
| A at arrival | 4y² − 19 |
| Head | (4 − y − 2p, y), northbound |

At y = 39 the measured clock is eight moves earlier and the measured area four cells smaller than the displayed formulas. The underlying height law and its boundary check are in [Corners](TkCorners.lean).

Over the whole infinite walk there are **431,625** visits to the origin at strictly positive times. The last is at move **17,565,564**. Every finite box is eventually left forever. Both opposite diagonal frontiers are unbounded. These two frontiers rule out every periodic translation of the tail, including a zero translation.

The area divided by time tends to **1/4**, and the proportion of the bounding rectangle already visited tends to **one**. The [fill proof](TkFill.lean) and [area-rate proof](TkCorners.lean) use every integer time. In each case convergence is expressed using scaled integer inequalities. For example, for every positive integer m eventually m times the absolute difference between 4A(t) and t is less than t.

## All extent changes

Write B(j) = T + 2,764j + 64j² for the two-lap block starts, j ≥ 0. At B(j) the bounding rectangle is [−45,44] × [−44,44] expanded by 2j on each side. In the following table each clock is relative to B(j). The table gives every change up to and including B(j+1). Each side moves out by one.

| Side | First lap | Second lap |
|---|---:|---:|
| East | 345 + 16j | 1,751 + 80j |
| South | 686 + 32j | 2,124 + 96j |
| West | 1,043 + 48j | 2,473 + 112j |
| North | 1,394 + 64j | 2,828 + 128j |

From T onward the width minus height is always one or two. [The extent theorem](TkExtents.lean) verifies the four attained extrema and excludes all earlier changes between consecutive rows of the table.

## When does A(t)/t exceed one quarter?

The integer condition is 4A(t) > t. Equality counts with the nonpositive side. The following statements concern **t ≥ T**.

| Event | Clock |
|---|---:|
| First strictly above | 7,292,576,027,455 |
| Last at or below | 7,292,586,829,460 |
| First clock from which all values stay strictly above | 7,292,586,829,461 |
| First strictly above among northern first arrivals y ≥ 40 | 7,292,592,230,308 at y = 675,120 |

**2,025,375 changes** of this truth value occur after T, all during the block j = 337,537. The east and south passages of the second lap each occur 337,538 times in that block. Their 16-move copies produce four and two changes each. The fixed segments contribute another 147.

To see why one finite check suffices, let D(t) count cells departed before time t. A(t) = D(t+1). At the start of block j, 4D(B(j)) − B(j) = 52j − 17,551,964. Each additional straight copy takes sixteen steps and adds four first departures. It leaves this difference unchanged and repeats the same internal values. The correction taking the block-start difference to 4A(t) − t stays between −2 and 56. This bounds every time outside the one transition block. Five checked pieces of the block locate its first positive and last nonpositive observations. A second calculation counts all intermediate changes, including those adjacent to equality. The [passage proof](TkStreet.lean), [inequalities](TkThreshold.lean) and [count](TkCrossings.lean) work on the exact walks.

At **eight trillion moves** the verified area is **2,000,000,207,916**, the head is at (−707,106,−322,750) facing north, and the box is 1,414,216 × 1,414,214. The [sample table](samples.csv) has all nine observation clocks. [Samples](TkSamples.lean) checks the head, direction, old raw read and area of each. [BoxChecks](TkBoxChecks.lean) checks all bounds. Heading codes 0, 1, 2 and 3 signify north, east, south and west.

## What is trusted?

1. [states.cpp](states.cpp) generates candidate boards. [prepare.py](prepare.py) converts them to short, independently checkable runs. Every run starts from an explicit integer pair. The proof of the whole chain begins with the literal blank state. It requires exact equality at every join. The generators are outside the trusted proof.
2. [KernelMove](TkKernelMove.lean) stores unreduced departure counts in 32-bit digits, with the head encoded separately as 32 times its slot plus the heading. The kernel reduces every move, grouped into proofs of at most 8,000 moves. No native evaluation oracle, trajectory hash or hardware simulation is used to certify the endpoints.
3. [Arithmetic](TkArithmetic.lean) bounds every digit by the elapsed time before interpreting positions. No digit can overflow in the checked prefix. Since every write adds one and the final boundary digits are all zero, the packed computation never departed from a boundary site. [Lattice](TkLattice.lean) consequently proves all displacements agree with the physical, unbounded lattice. The raw counter reduction is projected onto the word's actual colour modulus.
4. [Edges](TkEdges.lean) compares every needed dependency with the prepared entrance of the twelve-letter block. It checks the exterior is clear and the relevant upper rows have no prior departures. [Visits](TkVisits.lean) proves that positive raw counts identify all prior sites even if the physical label has returned to zero.
5. [Extra](TkExtra.lean) and [Segments](TkSegments.lean) rerun the lifted reference, splitting at the first northern arrival and at every change of extent respectively. [Peek](TkPeek.lean) certifies queries strictly within a segment after arbitrary numbers of copies. The [proof dependencies](axioms.txt) are recorded separately. The packed trajectory theorem uses no axioms. The final theorem uses the standard propext, Classical.choice and Quot.sound.

## Reproduction

Use Lean 4.34.1 with the standard library, Python 3.10 or newer with assertions enabled, a C++17 compiler, Bash and standard shell utilities. Supply the main three-phase and cubic supplement source directories, followed by a fresh, absent scratch path. The first source directory contains formal.sh. The second contains Metered.lean.

~~~sh
bash check.sh /path/to/three-phase /path/to/cubic /path/to/fresh
~~~

The [replay](replay.sh) and [interpretation](interpret.sh) can also be run separately. A fresh output directory is required for each. Keep the replay directory unmodified between these commands.

~~~sh
bash replay.sh /path/to/replay
bash interpret.sh /path/to/three-phase /path/to/cubic /path/to/replay /path/to/new-proof
~~~

The build is serial. Allow 2 GiB of scratch space and 4 GiB of available memory. A clean full run took about 15 minutes 46 seconds, used 284 MiB of scratch space and peaked at 2.13 GB resident on this machine. Timings reflect shared use of the machine. The [manifest](SHA256SUMS) lists all other files in this supplement.

For an independent short test, run this from the supplement directory. It replays the original block in an ordinary dictionary, checks the sample table and counts the threshold changes by segment. The long blank ancestry is checked by the full command above.

~~~sh
python3 -B check_tables.py /path/to/three-phase
~~~

The supplied files describe the specific literal rule above. The [earlier two-lap certificate](https://github.com/lcww1/turmite-field-atlas/tree/1506f68a20a89278f59c2d172ec7a8661a548bd4/data/short-sweep/two-trillion/crosscheck) includes the original northern checkpoint comparison.

