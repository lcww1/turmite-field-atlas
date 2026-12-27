# The same two poses, two outcomes

Liam Welsh (lcww1) · RLLLLRRRRR · Supplement to the 50–55 trillion run.

Run `python3 -I replay.py` in this folder. Standard library only. The natural cases use two home boards recovered independently of the forecasts. Each board is 132 × 152 unsigned colour bytes, x first from −55 to 76 and rows from y = −76 to 75. Pose codes N E S W are 0 1 2 3. A clock labels the departure before its write. Radius is max(|x|, y, −1−y), minimised over the target circuit with writes turned off. Home is (0,0,N).

* At 51,030,416,699,959 the two targets both joined at (44,9,E). Of 12 sites shared by the strict route prefix and the remaining home path, five were about to change turn. The earliest was (41,6,W) reading 4 at +10. Both routes broke. The detached circuit retained its original 64 poses and gained 16. Its minimum radius fell from 43 to 40.
* The later sample starts with exactly that ordered 80-pose circuit and the same digits on it. At 51,048,314,475,041 both joined at (43,6,E). All four shared sites held 2. No route broke. After home, the physical ant read (46,6,S) at +228 and (46,5,E) at +235.
* For a local control only, undo the 0→1 change at (44,9) on the second starting board. This restores the exact original 64-pose circuit. The opening trip still follows the same 508 poses. Its successor loses exactly those 16 added poses and both targets are read 16 moves earlier. No assertion that this edited board is reachable, or that the earlier failure had no part in producing the later board.

Includes both full local forecast files, the two SHA-256 receipt lines logged by the walker before their blocks and the physical outer departures (radius ≥27) for each pair of trips. The receipts are local records, not independent timestamps. This small replay skips the long intervening walk. The full study checks the intervening blocks. Each opening here is a single event with two correlated targets.
