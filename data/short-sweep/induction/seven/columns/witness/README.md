# Sharp local limits for five columns

[Seeds](paint.csv) · [Direct replay](replay.py) · [Results](results.csv)

Start at (−1,0) facing south with the indicated finite paint and zero elsewhere. One L step enters (0,0) heading east. Set the clock to zero there.

* Mask 55, job 15802, uses 36 painted sites. The first 1,111 departures after entry are quiet at seven. They reuse 30 old sites in five columns. The read at clock 1,111 at (9,−8) sees colour 2 after a trip of radius eight beginning at clock 999.
* Mask 107, job 6522, uses 38 painted sites. It reaches x = 19 at clock 770. Up to its first violation at clock 802 it reuses 28 old sites in five columns. The violation reads colour 2 at (11,5) after a trip of radius eight beginning at clock 690.

Thus the time and depth maxima for the local five-column test occur on physical walks with finite paint. The configurations satisfy the interior face parity equations at entry. Whether these tapes are reachable from an initially empty half-plane is a separate question. Only sites actually read count toward the reuse masks.

The seeds come from the recorded branches. Assign zero at each free root of the XOR forest and propagate the remaining labels. An occupied site with a first L reads 2. Set other occupied sites to 1. The replay checks the interior parity constraints, the 14 decision bits and every distance since the previous departure directly.

    python3 -B replay.py | cmp - results.csv

Golly 5.0 RuleLoader and the pinned TurmiteCore build agreed on every state from the entry through each alarm. With the seed before entry, the two final physical clocks are 1,112 and 803. The complete head traces establish the return intervals. The endpoint paint alone would not establish them.
