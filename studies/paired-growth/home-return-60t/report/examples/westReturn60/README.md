# The western return in 14 moves

Liam Welsh (lcww1) · RLLLLRRRRR · 55 to 60 trillion moves

Run `python3 -I replay.py` in this directory with Python 3.10 or later. No third-party modules or network access required.

Home at 57,868,857,053,916 is (0,0,N). Both 26-move passages are part of the same physical 988-move trip. The first begins 201 moves after home. Its westbound entries to x = −41 turn north. Digits 9, 8 and 8 on the three northbound arrivals there each turn the ant east. The second passage starts at offset 761. Layer numbers count the perimeter as zero.

home.gz holds one byte per cell in row order from (−55,−76) to (76,75) at that home, seed.gz the same projection at exactly 55 trillion. outer.csv contains every departure with max(|x|, y, −1−y) ≥ 27 for this trip. Heading N E S W is 0 1 2 3. The previous-departure clock is for the cell, irrespective of heading. The small example takes those clocks as inputs. The larger study checks the intervening history against the ledger and the final counters.

Each control imposes just the indicated entry pose on a separate copy, stopping on return to x = −38. On the earlier field the full 26 reads already match. On the field after the trip each passage takes 14 moves to the same exit. The earlier witness recorded this conditional prediction before the second physical trip. It made no prediction of the waiting time. Neither passage traverses the eight preselected cells on x = −39.

## Physical test of the repeat

The second home was at 59,503,151,275,152. return.gz is the recovered home field and return.csv is its outer ledger, in the same formats. The replay covers both home trips in full, 988 + 1,012 = 2,000 moves and 624 outer departures. It compares every digit and pose for the two 14-move passages and checks their exits. Their entries occur at 59,503,151,275,313 and 59,503,151,275,989. Both agreements come from the same trip. This follow-up was recorded while the main run was in progress, separately from the 500 pre-block forecasts.

On the board after this second trip both entries now last only two moves. From (−39,4,W) the digits 7 and 5 send the ant to (−38,5,E). From (−39,−8,W) the digits 8 and 5 send it to (−38,−7,E). This last test imposes the entry on a copy. The two-move prediction requires those turns to remain unchanged.
