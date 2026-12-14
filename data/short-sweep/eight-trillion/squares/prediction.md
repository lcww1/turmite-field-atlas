# Prediction for the sixteenth member

Frozen before new simulation at 2026-12-13 20:01:45 UTC

At n = 16 the oriented cyclic word LLLLLLLLLLLLRLLR rotated left by K = 14 is LRLLLLLLLLLLLLRL. On the blank square lattice, start at (0,0) facing north, x east and y north. At each move read the old colour indexed from zero, turn and increment modulo 16, then move. Count every visited site, including the start and current head.

I predict this exact blank-start walk enters a permanent expanding square. A closed induction from a finite block reached by two independent replays will count as success. A proof of a different regime refutes the prediction. Failure of particular cuts, extended wandering, resource limits or timeout leave the prediction open.

I will record the changes of visited extent and inspect individual corners, incoming poses, read histories and reachable strips. First try a two-lap certificate with separate cuts for all four sides. Orientation is fixed. Subsidiary hypotheses about exact speed, duration or number of laps are exploratory. The public ledger previously recorded a 10-million-step primary screen. This prediction tests a pattern inferred from six earlier lengths.
