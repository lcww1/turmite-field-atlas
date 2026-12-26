# Why the arc stays intact

Liam Welsh (lcww1) · RLLLLRRRRR · 41 trillion physical moves · 26 December 2026

**The other switches cannot reach the inside of the arc.** Close its complementary path with the edge between the two middle poses. The home path and the arc then run on opposite sides of this boundary. A parity argument explains why the original arc predicts the two new lengths even in examples with fourteen switches. The arrangement of the two intermediate circuits still matters.

[Study overview](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/arc-41t/) · [Geometric proof](report/notes/barrier.md) · [Length criterion](report/notes/exchange.md) · [Routes east](report/notes/entry.md) · [Short replays](report/examples/README41.md)

## The circuit exchange

The [previous study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/return-40t/) described a 12-move trip and an 868-pose circuit. Holding back the two middle switches in the calculation gives lengths 4 and 876. The middle pair then detaches the 11-edge arc and one home pose. The physical order of the reads stays fixed.

More generally, write n and m for the original home and second lengths. Provided the intermediate pair meets the [conditions](report/notes/exchange.md), an arc of y edges yields lengths n + m − 1 − y at home and 1 + y away. The original lengths trade places exactly when y = n − 1. We measure the arc before applying the other switches.

Of 73,252,210,528 complete trips between home cuts, 2,652,623,639 qualified for the two-switch comparison. Of these, 2,038,403,834 preserved both lengths. All involved unequal original lengths. The [complete table](report/data/sizes41.csv) includes lengths with no success. Here are the lengths with at least one.

| Original home length | Eligible | Preserved |
|---:|---:|---:|
| 4 | 2,564,541,924 | 2,030,855,158 |
| 12 | 79,156,260 | 7,442,080 |
| 20 | 7,314,318 | 101,502 |
| 28 | 1,246,004 | 4,769 |
| 36 | 273,953 | 286 |
| 44 | 66,734 | 36 |
| 52 | 17,686 | 1 |
| 60 | 4,873 | 2 |

Two distinct 60-move trips exchanged 59 poses with circuits of lengths 116 and 236. A 52-move trip exchanged 51 with a circuit of length 124. All three can be [replayed](report/examples/seam41.py) from digit boards extracted independently from the preceding physical measurements.

## Two full-board samples

Within [blocks 0 and 50](report/data/multiple41.csv), 48,768,923 multi-switch trips placed the opposite headings on one separate circuit. None of the other switches touched the interior of the original arc. Of the 491,899 that additionally met the intermediate conditions, 50,991 preserved both lengths. The comparison used the [entire ordered arc](report/data/arc41.csv) in every qualifying case. The two samples total 20 billion physical moves between checkpoint clocks, with the analysis extending back to the respective home cuts. The sample counts are separate from the complete two-switch census.

The [Lean modules](report/lean/modules) include [the two paths](report/lean/Seam41.lean), [the intermediate pair](report/lean/Prepare41.lean), [the ordered arc](report/lean/Arc41.lean) and [the lattice boundary](report/lean/Barrier41.lean). The [scope note](report/notes/barrier.md) spells out which geometric hypotheses are supplied. A small [independent check](report/examples/barrier41.py) tests those hypotheses on eight examples.

## Physical walk and predictions

The physical walk went from 40 to 41 trillion moves. It ended at (2,−2,S) with 20,064 visited sites, bounds x = −55…76 and y = −76…75. Its last home was 40,999,999,999,988. Counting complete trips starts at 39,999,999,999,996 and stops at the last home, excluding the twelve subsequent moves.

- The walk stayed at side 152. No site on the reverse path or perimeter was written. Six departures at four of the 352 gates gave no outward exits. The [conditional replay](report/data/conditional.csv) passed on all 101 measured boards. The prescribed 152-move approach changes (−55,75) once before the 570-move segment. A natural 153 to 154 transition is still required to test its duration.
- The first of the 21 monitored circuits opened at (35,2,E) at 40,026,476,603,417. It read 5,6,7,8,9,0 and remained joined to home at the next cut. Three of 216 approaches were seen up to and including the first switch. The unique minimum bound selected the correct pose. A lower bound of 31 completed trips was far below the [actual 1,939,486,793](report/data/guard-openings.csv).
- [Five eastbound arrivals](report/data/strip41.csv) reached column 45 on rows 6, 6, 0, 2 and 0 in the upper half. None reached column 46. The paired entries at (46,11,E) were never supplied. After the first two arrivals we recorded a [second conditional route](report/forecasts/row6.txt) to column 48. It needs four more undisturbed row-6 entries. [Controlled tests](report/notes/entry.md) check both routes.
- The [independent vector replay](report/data/vector-blocks.txt) checked all 100 ten-billion-move blocks, including the full cell ledgers, the final poses and 471 selected fields.
- Both reduced transcripts matched the physical checkpoint comparisons. Before the physical launch we saved the first 8 records of the primary run and 29 site records. In the separate sample comparison, [the first transcript](report/data/timing41.csv) had 19 of 126 records ahead and [the site transcript](report/data/readtiming41.csv) had 70 of 335. All 19 early primary records were block checks. None of its 26 trip records beat the physical sample. The 70 site records comprised 20 block checks and 50 event records. All 907 monitored departures agreed. A sample lag is evidence about logged timing. The other matches are retrospective checks.

The centre joined and left the home circuit 54 times each. It was physically read three times. As a separate control, the 103 fixed historical count differences were applied to the new starting board. Eight distinct read times [distinguished them all](report/data/different40.csv) by the first differing turn. This control uses the new board and does not reconstruct the earlier edited trajectories.

At the final home cut there are [12 monitored circuits](report/data/next-loops.csv) and [206 approaches](report/data/next-bounds.csv). The unique smallest bound is 38 at (41,0,E), requiring reads 9 then 0. This is a candidate for the next switch, with no estimate of the waiting time.

## Downloads

[Short replays](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-arc-41t-20261226/exchange-41T.zip) · [All examples](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-arc-41t-20261226/history-examples.zip) · [Full archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-arc-41t-20261226/ryzen-forty-one-trillion.tar.gz) · [SHA-256 checksums](release-sha256.txt)

The repository includes the short replays, Lean proofs, code and selected evidence. The full archive also supplies the physical ledgers, restart files and complete verification inputs.

## Checking the full archive

Run from the directory containing report. Python 3.10 or later, a C++20 compiler and shasum are required. Use a fresh work directory for expensive modes.

```sh
sh report/verify.sh
sh report/verify.sh --lean
```

The first command checks manifests, the start and restart data, the short replays and the recorded comparisons. The second adds compilation and kernel verification of all 110 modules with Lean 4.35.0.

- --wide tests all even approach rows from 0 through 18 to depth six.
- --multi repeats the two full-board samples, the arc tests and the board extractions.
- --exchange repeats the full two-switch census. It visits half-trips over a trillion-move interval and is expensive.
- --forecast regenerates the two reduced transcripts. --ledger replays physical selections.
- --waits, --vector and --search repeat ancillary calculations.

The [protocol](report/input/protocol.md) precedes the physical extension. The multiple-switch samples, wider approach search and geometric argument are follow-ups. The phase check uses the first home cut as its reference because that clock has residue 4 modulo 8. The [sampling note](report/notes/design.md) describes selection and the limits of the census.

Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch) that motivated this study.

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/arc-41t/) · [Attribution and reuse](../../../REUSE.md)
