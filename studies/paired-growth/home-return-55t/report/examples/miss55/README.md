# Five failed squares at radius zero

Liam Welsh (lcww1) · RLLLLRRRRR · Exploratory target 40, (−18, 37, W)

Use `python3 -I replay.py` here. This example was selected after observation. A single home board suffices for 1,176 consecutive moves. The gzipped colours are in x-fastest order, −55 to 76, with y from −76 to 75. Headings N,E,S,W are 0,1,2,3. Time labels the departure before its write.

The target's frozen circuit meets a central cell but misses the home pose (0,0,N). On five different four-move trips, it begins at radius zero, briefly joins the home route and is lost before the trip ends. On the first square, the old circuit has segments of 3 and 769 poses. The shorter part survives. This is the opposite outcome from the eastern example where the long part survives.

The code replays all 43 preparation trips starting at 50,563,304,933,836. A 12-move trip secures the route on the departure at 50,563,304,934,294. The ant returns to home ten moves later and reaches the target on the next trip at offset 187. The final trip takes 708 moves. The outer ledger checks all reads at radius ≥27. In this example, proximity alone is insufficient for survival.
