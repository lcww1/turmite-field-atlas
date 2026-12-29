# Reproducing field note 46

The package has three independent parts. The finite classification and blank highway certificates start from the rule words. The proof modules use Lean 4.34.1 and its standard library. The large LRRRLLR study uses compressed tables from a 100-billion-move orbit.

## Quick checks

Use Bash, Python 3.10 or later and the zstd command. From the unzipped folder run

    bash check.sh
    bash check.sh --lean

The second command includes the first and needs Lean 4.34.1 on PATH or via elan. It copies the proof sources to temporary storage, compiles them and replays the five exact modules through LeanChecker. See verification.log. The module FortyTwo is the original lemma of [note 45](https://github.com/lcww1/turmite-field-atlas/tree/8f3292df3df11dd3342226927f6e7ef5b86193b1/studies/corridors/returns). Constraints proves the necessary and sufficient layer test and checks its physical realisation. Bridge proves the preparation and conditional entry. Sweep proves two 20-step operations. Direct proves the 92-step launch. The axioms reported are standard. No empirical rows are imported into the proofs.

The Python scripts are intentionally separate from Lean. Run them with assertions enabled.

* family.py computes the local turn words, the last reads and the counts of compatible rules. The two words for the direct approach refer to matching **turns**. Identical old digits across different rules are a stronger condition.
* highways.py starts each of the 128 literal rules on a zero lattice, identifies a candidate then evaluates the finite translated-visit sums of section 1a. It also checks that the turn periods are primitive and that the designated 42-turn word is a cyclic shift in the 124 positive cases. The resulting highways.csv records displacement with y north, onset for the heading and for the joint read trace, alignment and maximum prior departures over infinite time. The last number uses unreduced visits. Only heights that the ant actually reads enter the maximum.
* geometry.py checks the 54-move return and exact square colours on 158 constructed interior examples. The general argument in the text is on paper. The 56 actual contacts are checked separately.
* audit.py recomputes the study counts, initial forecasts, first-return matches, single-crossing windows and ordered lists of edits. It checks the effect of replacing actual writes by the projected sweeps. The quick check depends on the supplied finite tables. It does not recompute the 100-billion-move walk.

## Full seven-letter replay

On a 64-bit Linux host with a C++17 compiler, libzstd headers, Python, Bash and zstd, use an unused scratch directory on a disk with 6 GiB free or more. The replay is deliberately serial. The regular check above is much quicker.

    bash rebuild.sh /path/to/new-directory

Optionally pass the absolute path to the existing note 44 snap directory as argument two. The raw snapshot format includes native size_t and should stay on the same platform. The scratch directory is retained. The two original input tables views and cuts are supplied unchanged from [notes 44 and 45](https://github.com/lcww1/turmite-field-atlas/tree/8f3292df3df11dd3342226927f6e7ef5b86193b1/studies/corridors). Use their rebuild scripts to regenerate those tables independently. The native experiments here used the previous even-billion snapshots and ran individual intervals in parallel. The single serial wrapper is provided to reproduce those passes in order.

The clocks program checks the finite grid margin and every billionth pose from blank before exporting snapshots. The blocks and watch programs overlap adjacent chunks by 41 and 42 moves respectively. Each pattern start belongs to one chunk. The pending and late passes resolve first contacts across boundaries. Only the earliest eligible later contact is retained. The extended pass records all relevant departures on gains. The impact pass checks the predicted clocks against the actual poses and all sites through the first differing square. These native programs and the reference clocks use world y north and headings N,E,S,W = 0,1,2,3. In the run frame u points forward and v right. Side codes 0,1,2,3 mean E,N,W,S.

## File guide

The tables in data with extension .zst are whitespace-separated UTF-8 text compressed using zstd. All digit strings include leading zeros.

| Table | Fields |
|---|---|
| words | frequency, 42 old digits |
| turns | clock, x, y, heading, number of blocks, first and last words, number of literal matching blocks |
| history | launch clock and preceding 92 digits |
| strips | launch clock, eight core digits, concatenated nine-digit layers through one beyond the last block |
| watch.tsv | S rows give preparation time, prospective origin x,y and heading, 43 digits, patch, forecast and first layer failing continuation. R rows give preparation time, first return time, patch index, relative heading, patch, forecast and first failing layer |
| late.tsv | first R rows across chunk boundaries |
| gains.txt | time of preparation, x, y, heading, initial forecast, time of first contact, final forecast |
| sweep | time of preparation, 11i + slot, departure clock, old digit, relative heading and length of the local LLRR match ending at this departure clipped to the chunk. The last diagnostic field is unused. Slot 10 means lane −1 and slot 9 means lane 9 |
| views | record time, side, level, tangent coordinate, radius, first mismatch x,y and digit |
| cuts | old time, side, level, tangent coordinate, radius, incoming error count, rail errors, first mismatch x,y,digit, first contact time, x,y and heading in record frame |
| contacts.txt | contact time, side, level, tangent coordinate, radius, p and start of diagonal run |
| landings | contact and arrival times, predicted pose matched, radius, mismatch x,y,digit and all old digits after the repeated blocks |

The .txt lists are the two native input lists reproduced by audit.py --lists DIR. Sweep events in overlapping intervals are attributed to their own trial. A measured difference in the launch forecast counts blocks of 42. LLRR corridor length is a separate quantity. The 364 gains are selected by comparison of initial and returning tape forecasts. A sweep that occurs and is then undone would not necessarily be represented there.

The HTML is a standalone reading copy. Its step control illustrates the two formal local operations. The Markdown source, source code, tables and verification log are included in the archive.

## Independent Golly check

The frozen Turmite Golly bridge with Golly 5.0 RuleLoader independently ran the literal seven-letter RRLLRLR from blank. I compared the complete nonzero substrate, head, heading and clock with the scalar walk in highways.py at three endpoints. All matched.

| Move | x | y north | Heading | Nonzero cells |
|---:|---:|---:|---|---:|
| 327 | 4 | −1 | East | 63 |
| 369 | 5 | −2 | East | 71 |
| 42,327 | 1,004 | −1,001 | East | 8,063 |

This is an endpoint check. Golly visited history was unmeasured. The bridge supports words up to length eight, so the longer rules rely on the finite certificates in highways.py. A copy of the bridge was used on the M5 research volume. Its raw results are separate from the archive.

To regenerate the optional page, install Python Markdown and run python3 page.py. The page embeds the display and uses no external scripts.
