# Secondary test from physical colour counts

During the repeated blank walk, using only the older 116,105-column record, the four profiles revealed an integer consequence for the **current number of sites** at each of four colours.

Write Nᵢ(x) for the number of sites at old colour i on first reaching column x. Define b = 98,394, D = 49,152 and

    Zᵢ(j) = Nᵢ(b+j+1) − Nᵢ(b) − Nᵢ(b−D+j+1) + Nᵢ(b−D).

For j from 2 through one or two crossings before the first paired-duration failure F, predict

    (Z₅,Z₇,Z₉,Z₁₁) = (uD−D, uD, vD, (v+1)D−2)

with u,v in {0,1}. Each new crossing changes exactly one bit. The first departure from these four states should occur at F−1 or F, and u should be 1 on the last good row if the departure is at F. If it occurs at F−1, earlier examples give Z₅ = 2 or 4 on that row.

These quantities can be checked directly by summing increments of the nonzero-colour populations. Each departure at old colour i−1 enters i and each at i leaves it. This uses neither assumed profile labels nor measured entry clocks in testing the equalities. The hypotheses were chosen after observing k = 5…14 and the known initial part of k = 15. They are exploratory and do not replace the primary break test.
