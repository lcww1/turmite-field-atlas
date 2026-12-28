# The 168th square

Liam Welsh (lcww1) · RLLLLRRRRR · panel marker 211, (−36,7,W)

Run `python3 -I replay.py` for just the 168 squares. Add `--walk` to compile walk.cpp with a C++17 compiler and replay the entire intervening sequence, using temporary scratch only. Python 3.10 or later. No network or external packages.

Beginning at home at 57,859,800,081,812, the continuous check advances 729,902,683 moves to the first read of the marker. It takes every physical step on the full field. Each time a turn changes on the marker circuit it recomputes that circuit. It compares every affected complete trip to affected.csv (start clock, end clock, one-based trip number, openings, attached at close), every four-move start to squares.gz and every outer departure through the read to outer.csv (clock,x,y,heading,digit). Each starting field has 20,064 digit bytes, x running fastest, x from −55 through 76 and y from −76 through 75. The single continuous seed is start.gz. Headings N,E,S,W = 0,1,2,3. The 53,469,361 complete trips include 592 that changed this marker’s circuit. Only 168 of these were four moves long.

The Python check cuts the old circuits at the headings opposite the square's switches. In 124 earlier two-switch cases the marker lay on the discarded segment. Four-switch cases account for the other 43 failures. All 167 briefly attached the marker within the square. The successful square reads 0660. Its opposite headings are now on separate circuits of 312 poses each. Both survive, giving a 628-move next trip. The actual marker appears 111 moves after the square ends.

The 168 attempts belong to a single marker, not 168 independent samples. This deliberately selected follow-up begins at the first qualifying square, long after the 55 trillion start of the wider study. The continuous check ends at the first read. The predicted complete next trip is checked separately on the saved fields.
