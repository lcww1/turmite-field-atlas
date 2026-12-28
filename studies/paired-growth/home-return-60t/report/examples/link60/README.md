# A 14-move path closes behind the ant

Liam Welsh (lcww1) · RLLLLRRRRR · Run `python3 -I replay.py` from this directory.

At 56,515,251,402,312 the circuit containing A = (46,5,E) and B = (45,4,E) is detached. Their frozen separation is 14. A 332-move trip joins the circuit at offset 123, loses it 32 moves later and reconnects it after another eight moves. Both positions on the future trip shift by twelve after the repair. Their separation stays at 14.

The following trip takes 724 moves. It reads A at offset 259 and B at 273. On the second visit to (46,4) the ant reads 4, and the path a future ant would see from A to B shortens from 14 to six. Two moves later the second visit to (45,5) separates the circuits. The ant is already beyond those exits. It reads B three moves after the split.

The standalone script replays 1,056 consecutive moves and compares all physical departures at radius ≥27. Fields are taken from the independent five-pose scan. The raw byte order of home.gz is x from −55 to 76 first and y from −76 to 75 second. Headings are N,E,S,W = 0,1,2,3. All clocks label the departure before the write. This example was selected after recording. The full study separates the locally registered forecasts from the later diagnostic on the 14-move link.
