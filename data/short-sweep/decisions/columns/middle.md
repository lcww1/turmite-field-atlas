# Fixed reads around the variable interior

A second exploratory analysis on x = 140,…,512 found this exact decomposition. The other two walkers are already running, with some entry clocks now visible. This test uses their measured durations to locate the cut. It makes no prediction of those durations. It is locked before inspecting any of their long read streams, before obtaining any of the following middle counts beyond the pilot, and before beginning the third replay.

Let p = x mod 2. Compare the actual old-label string of each interval x = 513,…,59,999 with the two-piece template in output/pattern.json. Positive labels are departure counts modulo 19 using representatives 1 through 19. A zero records a virgin departure.

- Start with begin, then (x − 140 − p)/2 repetitions of climb, then top. This is 8x − 40 + 70p reads.
- End with bottom, 157 + 9p reads.
- In between, the head should remain at most x − 4 in abscissa on every departure. Exactly three departure sites should be virgin, in sequence at offsets (−18,−87), (−18,−86), (−19,−86) from (x,x), with incoming headings east, north and west. They should occur on consecutive clocks.
- Count departures in the middle that could affect any later fixed piece, including the bottom of this same interval. Each location in the contact list has an expected multiplicity, including zeros. A negative second coordinate in this list is relative to latitude x. A positive one is relative to −x. Compare exact counts at each position.

An untouched cell in the earlier simulation is identified separately from a cell returning to colour zero. Any failure is retained. Tests can be scored even if other conditions fail, where interval length allows. The pilot locks and this document are local records.
