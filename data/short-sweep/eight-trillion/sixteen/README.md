# LRLLLLLLLLLLLLRL from a blank lattice

*Lean proof supplement · 13 December 2026*

[The final theorem](Final.lean) verifies all **124,255,940 physical moves** to the sufficient entrance and proves the infinite continuation. It also proves the exact number of positive returns to the origin, the limiting area rate and a late transition in the ratio of visited positions to elapsed time. The complete statement is in [Blank16.Result](Result.lean).

Start with a head at (0,0) facing north and all cells at colour zero. Move one site at a time. Read the old label, turn right at indices 1 and 14 modulo 16, left otherwise, and increment the departure cell. East and north are positive. This is K = 14 of the same three-phase cyclic family. A(t) counts the distinct head positions at all integer clocks 0 through t, inclusive. Each bounding rectangle includes the terminal head.

## Theorems from blank

The first arrival at y = 32 occurs at T = 124,255,940, with 3,884 visited sites. The head faces north at (−28,32). This is a sufficient entrance for the two-lap induction. Earlier rows can satisfy its clock and area formulas even when a particular earlier block fails to close.

For every northern height y ≥ 30 let p = y mod 2. The first arrival there satisfies

| Quantity | Exact value |
|---|---|
| Clock | 16y² − 50y + 124,241,156 − 8p |
| A at arrival | 4y² − 6y − 20 − 6p |
| Head | (4 − y + 2p, y), northbound |

At y = 29 the measured clock is eight moves earlier and the measured area four cells smaller than the displayed formulas. The underlying height law and its boundary check are in [Corners](Corners.lean).

Over the whole infinite walk there are **10,412,132** visits to the origin at strictly positive times. The last is at move **124,245,760**. Every finite box is eventually left forever. Both opposite diagonal frontiers are unbounded. These two frontiers rule out every periodic translation of the tail, including a zero translation.

The area divided by time tends to **1/4**, and the proportion of the bounding rectangle already visited tends to **one**. The [fill proof](Fill.lean) and [area-rate proof](Corners.lean) use every integer time. In each case convergence is expressed using scaled integer inequalities. For example, for every positive integer m eventually m times the absolute difference between 4A(t) and t is less than t.

## All extent changes

Write B(j) = T + 1,948j + 64j² for the two-lap block starts, j ≥ 0. At B(j) the bounding rectangle is [−32,31] × [−31,32] expanded by 2j on each side. In the following table each clock is relative to B(j). The table gives every change up to and including B(j+1). Each side moves out by one.

| Side | First lap | Second lap |
|---|---:|---:|
| East | 247 + 16j | 1,217 + 80j |
| South | 500 + 32j | 1,462 + 96j |
| West | 769 + 48j | 1,723 + 112j |
| North | 982 + 64j | 2,012 + 128j |

From T onward the width minus height is always zero or one. [The extent theorem](Extents.lean) verifies the four attained extrema and excludes all earlier changes between consecutive rows of the table.

## When does A(t)/t exceed one quarter?

The integer condition is 4A(t) > t. Equality counts with the nonpositive side. The following statements concern **t ≥ T**.

| Event | Clock |
|---|---:|
| First strictly above | 365,346,372,209,171 |
| Last at or below | 365,346,372,209,181 |
| First clock from which all values stay strictly above | 365,346,372,209,182 |
| First strictly above among northern first arrivals y ≥ 30 | 365,346,410,437,256 at y = 4,778,510 |

**Five changes** of this truth value occur after T, all during the block j = 2,389,238. All five occur in the fixed southwest corner of the second lap.

To see why one finite check suffices, let D(t) count cells departed before time t. A(t) = D(t+1). At the start of block j, 4D(B(j)) − B(j) = 52j − 124,240,408. Each additional straight copy takes sixteen steps and adds four first departures. It leaves this difference unchanged and repeats the same internal values. The correction taking the block-start difference to 4A(t) − t stays between −2 and 56. This bounds every time outside the one transition block. Five checked pieces of the block locate its first positive and last nonpositive observations. A second calculation counts all intermediate changes, including those adjacent to equality. The [passage proof](Street.lean), [inequalities](Threshold.lean) and [count](Crossings.lean) work on the exact walks.

At **eight trillion moves** the verified area is **1,999,973,535,855**, the head is at (−707,102,−124,830) facing south, and the box is 1,414,206 × 1,414,205. The [sample table](samples.csv) has all eleven observation clocks. [Samples](Samples.lean) checks the head, direction, old raw read and area of each. [BoxChecks](BoxChecks.lean) checks all bounds. Heading codes 0, 1, 2 and 3 signify north, east, south and west.

## What is trusted?

1. [states.cpp](states.cpp) generates candidate boards. [prepare.py](prepare.py) converts them to short, independently checkable runs. Every run starts from an explicit integer pair. The proof of the whole chain begins with the literal blank state. It requires exact equality at every join. The generators are outside the trusted proof.
2. [KernelMove](KernelMove.lean) stores unreduced departure counts in 32-bit digits, with the head encoded separately as 32 times its slot plus the heading. The kernel reduces every move, grouped into proofs of at most 20,000 moves. No native evaluation oracle, trajectory hash or hardware simulation is used to certify the endpoints.
3. [Arithmetic](Arithmetic.lean) bounds every digit by the elapsed time before interpreting positions. No digit can overflow in the checked prefix. Since every write adds one and the final boundary digits are all zero, the packed computation never departed from a boundary site. [Lattice](Lattice.lean) consequently proves all displacements agree with the physical, unbounded lattice. The raw counter reduction is projected onto the word's actual colour modulus.
4. [Edges](Edges.lean) compares every needed dependency with the prepared entrance of the sixteen-letter block. It checks the exterior is clear and the relevant upper rows have no prior departures. [Visits](Visits.lean) proves that positive raw counts identify all prior sites even if the physical label has returned to zero.
5. [Extra](Extra.lean) and [Segments](Segments.lean) rerun the lifted reference, splitting at the first northern arrival and at every change of extent respectively. [Peek](Peek.lean) certifies queries strictly within a segment after arbitrary numbers of copies. The [proof dependencies](axioms.txt) are recorded separately. The packed trajectory theorem uses no axioms. The final theorem uses the standard propext, Classical.choice and Quot.sound.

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

The build is serial. Allow 2 GiB of scratch space and 4 GiB of available memory. The fresh packed replay took 86 minutes 6 seconds and peaked at 1.57 GB resident. The geometric checks and final composition took a further 81 seconds. The two stages used about 316 MiB of scratch space in total. Timings reflect shared use of the machine. The [manifest](SHA256SUMS) lists all other files in this supplement.

The first run’s final log check expected a list of axiom dependencies. The packed replay theorem reported no axioms, so that text check failed after the proof had completed. The released script checks for the exact axiom-free message. This corrected check passed on the original output and the full geometric build imported and checked the result. The replay source, generated inputs and proof statements were unchanged.

For an independent short test, run this from the supplement directory. It replays the original block in an ordinary dictionary, checks the sample table and counts the threshold changes by segment. The long blank ancestry is checked by the full command above.

~~~sh
python3 -B check_tables.py /path/to/three-phase
~~~

The supplied files describe the specific literal rule above. They do not establish the same blank-start result for all lengths. The parent three-phase study supplies this rule’s original two-lap template.

