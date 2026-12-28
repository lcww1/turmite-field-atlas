# The western turn-back

Liam Welsh (lcww1) · RLLLLRRRRR · 55 to 60 trillion moves

Run `python3 -I replay.py` in this directory with Python 3.10 or later. No third-party modules or network access required.

Home at 57,868,857,053,916 is (0,0,N). Both 26-move passages are part of the same physical 988-move trip. The first begins 201 moves after home. Its westbound entries to x = −41 turn north. Digits 9, 8 and 8 on the three northbound arrivals there each turn the ant east. The second passage starts at offset 761. Layer numbers count the perimeter as zero.

home.gz holds one byte per cell in row order from (−55,−76) to (76,75) at that home, seed.gz the same projection at exactly 55 trillion. outer.csv contains every departure with max(|x|, y, −1−y) ≥ 27 for this trip. Heading N E S W is 0 1 2 3. The previous-departure clock is for the cell, irrespective of heading. The small example takes those clocks as inputs. The larger study checks the intervening history against the ledger and the final counters.

Each control imposes just the indicated entry pose on a separate copy, stopping on return to x = −38. On the earlier field the full 26 reads already match. On the field after the trip each passage takes 14 moves to the same exit. The repeat entries are conditional tests. No waiting time or next entry follows from them. Neither passage traverses the eight preselected cells on x = −39.
