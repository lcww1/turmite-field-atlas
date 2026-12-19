# A prepared gap that replaces eight of sixteen sites

[Initial paint](paint.csv) · [Read and write clocks](sites.csv) · [Direct replay](replay.py)

This example tests the **local** question. It starts with 24 prepared nonzero sites. The two crossings are last crossings only within the observed prefix. The example gives no evidence that the blank walk reaches this tape or that the configuration can be repeated.

At physical step 0 the LRL head is at (−1,0) facing south. The first turn takes it to (0,0) heading east. Call this arrival clock 0, so every clock below is the physical step minus one. East increases x, north increases y. The seed satisfies all right-face parity equations wholly in x ≥ 0.

The head stays in x ≥ 0 and crosses from column 0 to 1 for the final time in this prefix at clock 66, arriving at (1,5) heading east. The gap reaches column 7. Before the first violation, the head reaches column 17.

| Measured from | Active sites | Columns | Rows | Last first read of an active site |
|---|---:|---:|---:|---:|
| Clock 0 | 16 | 7 | 7 | 157 |
| Clock 66 | 16 | 7 | 5 | 157 |

The gap consumes eight sites, supplies eight, and leaves eight untouched. At (4,3) and (5,3) the gap both consumes and supplies a site. For instance, the first read of (4,3) at clock 29 sees colour 2. The last write there in the gap occurs at 45 and the first read after the second entrance sees colour 2 at 101. A later write can supply the same colour the gap consumed.

Departures through clock 661 pass the radius-seven checks. At clock **662**, a read of colour 1 at (9,5) follows a return of radius **10** since the previous departure at 130. This stops the example. For a nonzero first contact with the prepared paint we test only positions from the initial pose. A physical history of the paint before that pose is unknown.

The stock counts use nonzero first contacts in the indicated suffix of clocks 0 through 661. In [the table](sites.csv), columns `first_read` and `next_read` refer to the first contact at or after clock 0 and 66 respectively, recorded only when nonzero. Thus the same untouched site has identical entries in those two columns. `last_write_in_gap` is the final departure time at the site through clock 65.

    python3 -B replay.py | cmp - sites.csv
    python3 -B replay.py --trace

The trace lists physical steps 0 through 663, with compass headings N, E, S, W encoded as 0, 1, 2, 3. Each row gives the position, incoming heading and colour there after the stated number of moves, before the next read.

On the M2, Golly 5.0 RuleLoader and the production CPU bridge agreed on all 663 physical transitions, ending at (9,5) facing west over colour 1. This checks the motion of the prepared ant. The interval measurements above come from the replayed head path.
