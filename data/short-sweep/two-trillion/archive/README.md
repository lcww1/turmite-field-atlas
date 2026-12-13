# Which highways have earlier matches?

This comparison accompanies the four studies and was undertaken after the new detections. The [summary](summary.csv) separates the literal blank-start record, the chronological turn order and the infinite drawing made by the path. A cyclic shift of the turn order or a whole reflection is allowed for matching. We never reverse time or change a physical rule to force agreement. The coordinate origins of the eleven-letter traces here are detector witnesses. The companion study records the earlier exact onsets.

## Findings

- **LLRRRLRR**, period 1,940. The new short path requires 44 successive turns at a fresh site. No proportional descriptor or visit-histogram record was found in either pinned volunteer file. The only primitive compatible L-first spelling of length less than 44 is the eight-letter word itself. No matching drawing or order occurs in the illustrated index or McNamara’s 566 seed records. These are bounded searches, with no priority claim.
- **LLLRLLLLRLL**, period 1,152. The 38-letter prefix singles out this literal up to length 36. The one proportional volunteer assignment, rule 479952639 at double period, disagreed in order and drawing.
- **LLLLRLLLLLR**, period 396. All 29 proportional assignments failed the 31-letter prefix test. Direct replays also differed in their drawings. The 24-edge drawing itself occurs elsewhere, including the 252-turn LRLRL from the Field Atlas. Its order differs.
- **LLRLRRLRLRR**, period 272. The forcing prefix is only nine letters. Of 42,002 assignments with compatible period, unsigned drift and absolute winding, 40,724 also passed that prefix test. Replays found 3,676 with the same order, 16,548 with the same undirected edges in another order and 20,500 with different edges. Of these, 88 needed a higher probe ceiling. The earliest observed position onset in the ordered matches is **1,734** for volunteer rules 102665908, 165769547 and 434205003. The 11-letter onset is 9,824,975,249. A common order alone says little about entry time.

These are numbered assignments, with the two-dimensional volunteer convention retaining the literal ending in R. The numbers are neither independent experimental subjects nor estimates of prevalence. The dates and discoverers of individual entries were not audited.

## Necessary and sufficient conditions for these prepared paths

Run the trace forwards and imagine translates in both directions along its drift. In a strip far enough ahead of a finite start, every site begins blank. Its chronological list of departures therefore forces the corresponding initial letters of the cyclically repeated rule. A different rule must supply all these turns. This is necessary for realising the specified path, including cyclic shifts because the remote sites experience the same chronological lists. Working in L-first convention fixes the orientation by the first turn on a fresh site.

Conversely, consider a specific phase. Initialise each site that the future path will read with the number of departures in virtual earlier copies. Only a finite overlap contributes. For each supplied trace we replay one full period and check that all counters on the translated future read set equal their initial values after shifting back. The drift is nonzero. Once copies have passed the observed coordinate width both counters vanish. The equality inducts to every subsequent copy. Since the check uses absolute counts, reducing the starting counts modulo a compatible length suffices. For a rule of length less than the needed prefix, its periodic repetition must supply every letter. We enumerate all primitive lengths through the prefix size by taking and repeating each possible initial segment.

The file entrances.json gives finite starts with the head at the origin and headings numbered N,E,S,W from zero. Each triple is east, north, initial count. All unlisted sites have count zero. These are sufficient seeds only. A prepared launch does not predict entry from blank.

## Verification and credit

~~~sh
python3 -B src/local.py
python3 -B src/summary.py
~~~

The offline checks replay the prepared paths, verify their infinite extensions and compare chronological orders against the stored replay cycles. The first-pass summary in data/overview.csv identifies the 88 incomplete probes. data/comparisons.csv.gz preserves all first-pass rows, and data/extension.csv replaces just those 88 in summary.csv. A target match in the extension adds to the first-pass total. The raw screen includes possible multiples of the nominal period with proportional unsigned displacement and either sign of winding. A separate pass without a period ceiling agreed. The edge comparison uses the companion atlas geometry implementation.

The full rebuild requires C++17, Python 3.11 or newer, gzip and the pinned external files. It can take hours. Set absolute input directories and invoke `bash src/rebuild.sh NEW_DIRECTORY`. No original research files are written.

- HIGHWAY points at [the Highway Atlas snapshot](https://github.com/lcww1/turmite-highway-atlas/tree/d777db3ba801089c8569ac8eb30ad8950f8ba64f), supplying its [comparison methods](https://github.com/lcww1/turmite-highway-atlas/blob/d777db3ba801089c8569ac8eb30ad8950f8ba64f/METHODS.md), indexed paths and Walker implementations.
- TIM points at [Tim McNamara’s snapshot](https://github.com/timClicks/turmite-autoresearch/tree/e56a649706e0209c734ec5cc7a9ae3b0a064cba2), especially [the seed table](https://github.com/timClicks/turmite-autoresearch/blob/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/experiments/archive/2026-10-highway-preconditions/results/seeds.tsv).
- MAPS contains [510M.csv.gz](https://langtonsant.es/downloads/db/510M.csv.gz), [highways.csv.gz](https://langtonsant.es/downloads/db/highways.csv.gz) and [highways_hist.csv.gz](https://langtonsant.es/downloads/db/highways_hist.csv.gz). Credit to [Langton’s Ant Project and its volunteers](https://langtonsant.es/). The map and descriptor files are snapshots. The live downloads can change. The digests are in src/eligible_orders.py. The bulk source files are excluded.
