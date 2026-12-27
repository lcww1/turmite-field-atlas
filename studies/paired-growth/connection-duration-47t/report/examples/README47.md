# Why the same opening can last 114 or 413 moves

Liam Welsh (lcww1) · RLLLLRRRRR · December 2026

Open [the side-by-side viewer](duration.html) offline. Select a pair and step through its departures. The [original eastern study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/eastern-return-46t/) provides the natural witness. Tim McNamara's [slow-grower census](https://github.com/timClicks/turmite-autoresearch) motivated this work.

## Definitions

Each departure reads digit d, increments the site modulo 10, turns left for 1–4 or right for 5–9 and 0, then moves. The pose includes the incoming heading. With north up the heading codes are N=0, E=1, S=2 and W=3. Home is (0,0,N). A target is connected when iterating the current turns from home **without writing** would reach it. The physical ant writes. A connection does not guarantee a physical visit.

The opening departure at (44,3,E) reads 0. We call it offset 0. It joins a detached 32-pose circuit containing Z = (48,7,E). A cut at offset k means Z first leaves the frozen home circuit after the departure at opening + k. The changed board exists one move later. A later recovery cannot extend this first connection.

## Two same-clock examples

At 45,218,309,932,811 the actual walk opens the link for 34 moves. One edited board opens it for 70. The first different decision is at offset 3 on (45,1,S), reading 2 versus 0. Positions differ at 4. Both eventually cut at (39,−6,W) reading 4, sharing their final 17 departure poses. Erasing repeated poses in chronological order removes 44 moves from the longer walk and none from the shorter walk. Their remaining lengths are 26 and 34. This decomposition explains the difference of 36 without assigning a fixed length to a detour.

The next contrast holds **all initial turns** fixed. Masks 2823 and 2855 differ at only (45,−1). At offset 11 both turn left there, reading 4 versus 3. On the return at offset 15 the digits are 5 versus 4. Their turns differ and positions first separate at 16. The 114-move walk cuts at (39,−6,W). The longer walk first changes the route to Z at offset 304, inserting 48 poses. Eight changes reshape the route before it cuts at (42,−2,N) at 413. Both cuts read 4. These two engineered boards illustrate the effect of a future revisit. Neither is asserted to occur naturally.

## Exhaustive controls

Start from the two pre-opening home boards at 45,218,309,932,580. Mask 0 is the natural board. Mask 8191 uses the prior 99/4 control, reconstructed in hybrids47.py. The boards differ in 13 digits. Each set bit selects the control digit at the corresponding site, sorted by y then x as listed in effects47.csv. No differing cell is visited during the first 231 moves. The target loop is unchanged. These 8,192 combinations cover only this product of choices.

* There are 124 distinct durations, ranging from 34 to 413, and no arrivals at Z before the first cut. All 8,192 cuts read 4. The sites are (39,−6,W) in 7,070 cases, (42,1,W) in 864, (43,−2,W) in 192 and (42,−2,N) in 66.
* The five bits that change the initial turn divide the controls into 32 groups of 256. Duration varies within 24 groups. In the most variable group there are 41 durations. The (45,1) choice changes duration in all 4,096 matched pairs. The largest absolute single-site effect is 371 moves at (44,−2), which also changes the initial turn.
* The fixed-suffix test can certify 1,024 cases here. For the remaining 7,168 a site could be revisited after its turn changes. Rejecting those cases is essential. The separate updating method below handles all of them.

## When a switch leaves the target connected

Store only the frozen route from home up to **but excluding** Z. On the appropriate lattice parity, a switching write exchanges the exits of two opposite arrivals. If neither is on the route the route survives. If both are there the first skips ahead. Otherwise follow the alternate exit on the old map. A return to its own arrival inserts a loop. Reaching home without Z cuts the connection. A write at the target itself cannot by itself invalidate the incoming path.

The procedure still advances the physical walker one move at a time. It reassesses a branch only for 9,358 of the 180,295 switching departures. The first route change cuts the connection in 7,934 cases. In the remaining 258 it first inserts a circuit. The longest deferral from first route change to cut is 173 moves. All cut times, poses and digits agree with a separate C++ replay that recomputes membership from home after each turn change.

## A controlled extra 16 moves

On the 19/4 opening board, 12 moves later than the first experiment, vary (45,1) across 1–4 and (44,1) across 5,6,7,8,9,0. All 24 boards start with identical turns. The 1 and 3 rows first make different decisions on the third visit to (45,1,S) at offset 11. They meet at (44,1,W) at offsets 28 and 12. All later poses and frozen home circuits agree up to the cut for each of the six second digits. There are still 13 differing digits at alignment. The only differing current turn, at (48,2), lies outside the queried sites. The finite visit budgets in duration47.py check that no later relevant turn can differ before the first cut.

## Reproduction

Use Python 3.10+ with its standard library. Only the full-cycle C++ comparison needs a C++20 compiler. The commands compare to the stored tables. No network access is required.

```sh
python3 eastern46.py
python3 pair46.py
python3 duration47.py
python3 hybrids47.py
python3 swing47.py
python3 branches47.py
python3 view47.py
```

For Lean 4.34.1 run the following from the extracted directory.

```sh
mkdir -p build
export LEAN_PATH="$PWD/build"
for m in Survival Forward Prefix47 Alignment47
do
  lean -DwarningAsError=true -o "build/$m.olean" "$m.lean" || exit 1
done
leanchecker Prefix47
leanchecker Alignment47
```

Prefix47.firstLoss proves that a sequence of certified insertions, shortcuts and unaffected paths followed by a bypass gives the first loss. Alignment47.align proves suffix agreement from turn agreement over finite visit budgets on a covering region. The Lean results are conditional path theorems. The board reconstruction, checks of the hypotheses and numerical counts are executable experiments. The compact witness uses selected trips from the 46-trillion study. Full coverage of the gaps belongs to that study's archive.

