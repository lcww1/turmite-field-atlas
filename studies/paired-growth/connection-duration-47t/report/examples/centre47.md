# A natural four-move connection

Liam Welsh (lcww1) · RLLLLRRRRR · 46–47 trillion moves, block 93

Run `python3 centre47.py` with Python 3.10+ in the extracted folder. No dependencies. The input is the 132 by 152 digit field at the start of a measured 356-move trip from (0,0,N). The origin of the byte array is (−55,−76), with x increasing first, then y. Headings run N, E, S, W from 0. A move reads the digit, increments it modulo 10, turns left on 1–4 or right otherwise, then steps forward.

At 46,926,723,120,701 a read of 0 at (43,0,E) brings a 12-pose loop onto the frozen home circuit. One move later, (43,−1,S) reads 0 and removes the last three poses. The opposite arrival (43,−1,N) remains reachable at zero-based index 8. Changing the outgoing turn does not prevent reaching that pose. The first implementation wrongly removed it as well.

The other nine poses survive until 46,926,723,120,705, when (41,−2,W) reads 4. These include **(44,0,S)** at index 2. The ant never physically visits that pose during this trip. The script computes the frozen home circuit after every writing step, then compares both forecasts with each measured first loss. The initial and corrected calls were both deposited before physical block 93 began.

The packet includes both original block files. Their SHA-256 digests match the receipts in centre47.json. The first receipt is the physical program's read of the original file's digest. The separate strict record lists block number, cap, digest, timestamp in Unix nanoseconds and number of blocks already started. These are local measurement records. Full coverage and independent counter replay are documented in the 47-trillion archive.

Thanks to Tim McNamara for the slow-grower census that motivated this study.
