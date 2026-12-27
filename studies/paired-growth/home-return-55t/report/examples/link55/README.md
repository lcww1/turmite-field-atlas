# A two-move route lasting 1,416,321,895,237 moves

Liam Welsh (lcww1) · RLLLLRRRRR · Run `python3 -I replay.py` with Python 3.10+.

The route (45,4,E) → (45,5,N) → (46,5,E) needs a left turn, then a right turn. For this rule the first colour must be 1 through 4, and the second must be 0 or 5 through 9. Only writes on those two cells can change this local fact.

* The write at 52,503,311,909,077 changed 0 to 1 at the first cell. The second held 9. A two-move link was now present on the frozen board.
* It carried the ant at 52,662,474,169,525 and again at 53,919,633,804,313. The two corresponding reads at (46,5,E) came two moves later, exactly as filed.
* The second passage itself ended the link. At 53,919,633,804,314 the ant read 0 and turned right at the intermediate cell. That write changed what a future visitor would see. The new frozen route took six moves. At 53,919,633,804,317 another write separated the circuits.

The script checks local digit continuity, previous-write clocks, both deliveries, three forecast digests and six full trips. The first trip also shows a cut and a repair with equal length 193 but different poses at offsets 132–134. The compact ledger is the extract for the three cells from t = 52,503,311,909,074 through 53,919,633,804,317 inclusive. It uses the previous write at each site regardless of heading. The full study checks the extract against the complete physical ledger. This replay does not rerun the intervening trillion moves. The two-move explanation was identified after the observations.

The three field records each consist of the home clock as an unsigned little-endian 64-bit integer and 20,064 colour bytes, x fastest from −55 to 76, y from −76 to 75. Home is (0,0,N). Clocks refer to the instant before departure, headings N E S W are 0 1 2 3. The first board in each pair is recovered separately from forecasts.
