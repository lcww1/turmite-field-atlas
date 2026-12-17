# From a highway to an expanding walk by changing one decision

We changed the letter read on the last departure using a colour outside the eventual highway's first K decisions. This change is permanent from that departure, and preserves the board accumulated up to that point. The [original experiment](../selection/README.md) left six switched trajectories without highway certificates after the extended probes. **Five of the six now have verified expanding schedules.** For each of those five, reversing one turn at the indicated clock changes the asymptotic velocity from nonzero to zero. Switching the same letter one clock later has no effect on the original trajectory.

| Original rule | Zero-based switch clock | New rule | Certified block start | Columns per block | Limiting new sites per move |
|---|---:|---|---:|---:|---:|
| LLRLRRLLLLLLLLRRLLLLL | 241,198 | LLRLRRLLLRLLLLRRLLLLL | 1,303,641 | 6 | 1/12 |
| LLRLRRLLLLLRLLLRLLRLL | 255,330 | LLRLRRLLLLRRLLLRLLRLL | 425,413 | 4 | 2/15 |
| LLRLRRLLLRLLLRLRLRRLL | 3,175,283 | LLRLRRLLLLLLLRLRLRRLL | 3,749,785 | 4 | 2/15 |
| LLRLRRLLLRLRLRLRLRLLR | 444,313 | LLRLRRLLLLLRLRLRLRLLR | 714,993 | 4 | 2/15 |
| LLRLRRLLLRLRRRRLRRLLR | 1,456,401 | LLRLRRLLLRLRRRRRRRLLR | 725,627,771 | 24 | 1/4 |

[Explore all 265 switches](../selection/choice.html) · [Schedule arithmetic](output/proved.csv) · [Independent continuations](output/replay.csv) · [Every rejected proposal](output/probes.csv)

## Late entry into a fast expansion

The last row illustrates why the initial failures matter. At 700 million moves the switched walk had visited 1,550,841 sites. At one billion it had visited 73,297,406. At move 725,627,771 it first meets the [displayed schedule](output/long/LLRLRRLLLRLRRRRRRRLLR.json) at (1,080, −957) facing east. Earlier times may allow a different certificate. Block n advances by (24, −24) and takes 841,248 + 18,432n moves. The filled area grows as 2,304n² to leading order, giving 2,304 / 9,216 = 1/4 in physical time. This is a result about the switched context. The same literal word from a blank grid may behave differently.

The [modified search](source/large.py) works on late first arrivals. For this row it stores reads beginning at move 700,000,000 and preserves the absolute clock. The [independent verifier](source/whole.cpp) starts at zero and replays the whole prefix, applying the change at move 1,456,401. It checks the switch colour and the block entry, followed by 81,346,394 interior reads through block 98 in the square of radius 2,500. The [exterior tests](source/delayed.py) reduce all remaining reads by integer translation. These conditions also check the area given by the union of the scaled triangles.

## What the evidence means

The [four earlier schedules](output/polygons) use the same [integer argument](../guards/README.md) as the unedited class, with a [different prefix verifier](source/verify_poly.py) that retains the pre-switch board. A block of index n contains n copies of each repeated piece. Its duration is affine in n and its displacement is fixed. Consequently the number of blocks is of order the square root of elapsed time, and excursions within a block are of the same order. No such walk can have a translating tail of nonzero drift. The argument assumes the concrete verifier and integer calculations, outside Lean.

The [secondary replay](source/batch.cpp) follows every switched trajectory through the last probe. At each nominated period it checks the next block on a temporary overlay, leaving the ongoing walk intact. All 1,355 proposed local repetitions failed. Five failed at the next copy and the other 1,350 failed the forward-ray test. We checked the copies, primitive headings and rays independently of the two negative shortcuts. A failure of a ray test rules out that witness at that time. All proposed clocks reached by the certified schedules can also be checked against the [closed-form projections](source/projection.py). All 1,311 scheduled positions and headings agreed at the probes, intermediate 100-million-move samples and final clock after entry.

One edited start remains open. At 20,054 moves the original LLRLRRLLLRLRLLLLLLRRL switches to LLRLRRLLLRLLLLLLLLRRL. Its [observations](output/paths/LLRLRRLLLRLRLLLLLLRRL.csv) end at 3,992,997,462 moves and 395,933,289 visited sites. The early record boundaries are consistent with a growing region. We have no infinite certificate for it.

## Reproduction

Use a fresh copy alongside the selection directory. Python 3.11 or later with assertions, a C++17 compiler and Bash suffice. Start in this directory. The short verification uses the four supplied schedules and the delayed schedule, including its full prefix. To regenerate proposals, run the two optional search commands before their corresponding verifications.

~~~sh
mkdir -p work/{sides,poly2}
for unit in extract whole batch
do
    c++ -std=c++17 -O3 source/$unit.cpp -o work/$unit
done
# Optional search for the early schedules
python3 -B source/recover.py
python3 -B source/verify_poly.py output/polygons/*.json >output/early.csv
# Optionally append --search to regenerate the delayed schedule
python3 -B source/delayed.py
python3 -B source/assess.py
~~~

For the full physical comparisons, rerun the extra loop and assessment. Each process touches only the occupied part of its virtual grid.

~~~sh
for file in ../selection/late/*.txt
do
    w=$(basename "$file" .txt)
    work/batch "$w" "$file" >"output/paths/$w.csv"
done
python3 -B source/assess.py
~~~

The [data for the viewer](output/display.json) show the limiting sectors for expanded trajectories and sparse sampled positions for the remaining open walk. Those points are observations, with no implied path between them.
