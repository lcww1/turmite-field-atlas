# Five forecasts and a six-move reconnection

Liam Welsh (lcww1) · RLLLLRRRRR · 25 December 2026

Run `python3 check.py` in this folder with Python 3.10 or newer. It uses no network or third-party libraries. It recomputes the traffic and route forecasts and steps the ant from each supplied board to the first solo passage. The cases illustrate different outcomes. Use the complete study for frequencies.

* **49** is the first new primary separation. At the first changed home, the traffic call missed the first site reached, (−6,7). Traffic divided by the cost of changing turn correctly named (1,7). That connection held through the next home and P won on the next trip.
* **94** is another new primary case. The historical traffic rule named (−1,3) for both events. The first visit was one cell to the west at (−2,3). The first switch came 107 moves later at the predicted (−1,3). The link held and P won on the next trip.
* **45** was sampled in a previous study, so it is outside the primary set. The forecasts named the two different sites exactly. A cut 34 moves after the switch broke the connection. P still won later.
* **44** was already separate at opening. The calls missed both sites. Historical counts at (0,−1) and (0,0) were 85,856,085,730 and 85,856,085,729. Both digits were 3. The ant started on the latter site, read 3 there, and returned four moves later to switch it on read 4. Q won. This is the example that motivated the separate second-half comparison of path order.

* **72** is a repeat of a previously sampled pair. Both events were at (0,15) on read 0, six moves before a cut. Traffic per visit needed to change turn chose (2,15) on the other circuit. Including the cost of reaching the site picked (0,15). Q won later. In case 49 the same change of method lost a correct switch call.

## One more trip

Case **87** in `reunion.json` starts at the home just before the two circuits reunite. The checker walks the full 388 moves. The initial circuits have 20 and 24 poses. On move 29,830,080,615,843, Q links to home and expands to 400 poses. Three moves later both passages belong to a single home circuit of length 420. Another three moves later, the link to home is lost. The two passages remain together on a 56-pose circuit through the closing home. This new case has no distinct pair at C, so it contributes only to the earlier stage of the cell test.

## Conventions

Each `cases.json` record starts at a real home, the origin facing north, after the first change of either detached circuit. The board is a list of rows beginning at y = −76. Columns start at x = −55. Positive y is north, with headings N,E,S,W encoded as 0,1,2,3. Turn right on 0 or 5–9 and left on 1–4. Increment the departure colour modulo 10 and advance one cell. A trip ends at the next home. A read clock counts completed moves before that read.

The third entry of A gives a unit heading e. B is one step behind A. P faces e one step ahead of A. Q faces e at B. Use the cells' current turns without writing to trace the two frozen circuits. Their sites occurring under only one heading are exposed to the opposite heading. Each port lists x, y, the exposed heading and the historical departures during 26–27 trillion. The first-visit call favours the largest count. The first-switch call divides by the visits required to change turn. Ties use row order then column order. The printed observed arrays give x, y, clock and departure digit. The checker compares the first temporary connection to membership at the closing home and walks through the winning trip.

To estimate access, the checker finds the cheapest route from home to each exposed heading on the frozen board. Following a current turn is free. Taking its opposite costs the number of visits needed to change the turn. The route forecast minimises this sum for a visit, adding the target's own cost for a switch. Ties use the matching traffic rule above. These are scores. A real ant makes writes on the way and cannot choose its turns.

These examples reproduce local continuations and use the supplied historical traffic. The full study contains the original ledgers and raw checkpoint replays. Tim McNamara’s [census](https://github.com/timClicks/turmite-autoresearch) motivated the work.
