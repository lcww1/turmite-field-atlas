# The cubic approach to the east square

*Lean supplement to the three-phase study · 13 December 2026*

The [main theorem](Conclusions.lean) proves the blank-start approach, the infinite continuation, the exact northern arrivals and the area limit together. This supplement extends the earlier proof record in the three-phase bundle.

For each integer **k ≥ 9**, let **n = 6k + 3**. Use the n-letter word with right turns at indices 2 and n−1, left everywhere else. Equivalently this is K = n−3 in the study's three-phase family. Begin with every cell at zero, a head at (0,0) facing north and east and north positive. A move reads the old label, increments the departure label modulo n, turns and advances one site. The physical model is [defined here](Future.lean).

The first arrival at y = 10 is northbound at (−6,10). The clock and the number of right turns are

- **T = 48k³ + 120k² + 264k + 2,184** completed moves
- **16k² + 32k + 396** right turns.

Exactly **403** sites have been visited, including the terminal head. From this point the absolute head and heading agree at *every* subsequent move with the fourteen-letter rule at its own corresponding time, T₁₄ = 2,804. The entire visited sets agree as well. The omitted central rectangle is [−7,6] × [−6,6]. All unreduced departure counts outside it agree exactly at the two entrances. The proof allows different histories in its interior.

For each height h ≥ 10 write p = h mod 2. The same theorem gives

| First arrival at height h | Value |
|---|---|
| Clock | T + 24h² − 38h − 2,020 − 12p |
| Head | (4 − h − 2p, h), northbound |
| Distinct positions visited | 4h² + 3 − 2p |

The area divided by time tends to **1/6** over all integer times. The two opposite diagonal frontiers are unbounded and every fixed box is eventually left forever.

## Scope and boundary

[Cubic.cubic_square](Conclusions.lean) covers every k ≥ 9. The infinite induction covers every k ≥ 20. Finite proofs starting from blank close k = 9 through 19 in the kernel. [Cubic.extended_square](Conclusions.lean) also treats k = 3 through 8, where the entrance times exceed the displayed cubic by 256, 88, 76, 36, 24 and 24 moves respectively. The corresponding right-turn totals are 676, 792, 966, 1,170, 1,408 and 1,680. The explicit countercheck at k = 8 is [Cubic.boundary](Conclusions.lean). The fourteen-letter reference itself has a blank-start proof, [Cubic.fourteen](Conclusions.lean). These claims concern the one starting phase and the lengths stated.

## Reproduce

Use Lean 4.34.1 with the standard library, Python 3.10 or newer with assertions enabled, Bash and cmp. The first argument is the existing three-phase source bundle containing formal.sh and the affine directory. Its original SHA256SUMS file had SHA-256 4993faedab6116a3c58e2901e1092c4c52b942cf6f2d10b7475a8fc89c0fb967. The second argument is a fresh, absent scratch directory. From this directory run

~~~sh
bash kernel.sh /path/to/three-phase-bundle /path/to/fresh full
~~~

The shorter route, using a different scratch directory, checks k ≥ 20 with the infinite continuation and area limit. The comparison with the fourteen-letter reference from blank, smaller k and the boundary tests belong to the full route.

~~~sh
bash kernel.sh /path/to/three-phase-bundle /path/to/another-fresh long
~~~

The full build ran serially in about 4 minutes 20 seconds here with other work under way. Its scratch files occupied about 52 MiB. The finite case modules were each checked separately in one thread, with the largest measured process near 1 GiB resident. These observations are workload estimates.

[generate.py](generate.py) reconstructs the five parameterised schedules from the existing integer-affine description and computes direct candidate runs for n = 14 and k = 3 through 19. The script compares all 23 generated sources byte for byte to the supplied inputs. All Lean modules are recompiled in fresh directories. No native evaluation oracle, special axiom, long-run checkpoint or input simulation result is trusted for any conclusion. The recorded [axiom output](axioms.txt) is from the complete serial run. The final theorems depend on the standard propext, Classical.choice and Quot.sound. The [manifest](SHA256SUMS) covers this supplement apart from the manifest itself.

## Proof outline

1. [Pulse](Pulse.lean) proves that q complete all-left loops visit the four ordered square sites q times each. It covers the next zero to three left turns and the optional final right. [Cone](Cone.lean) checks each site's whole read interval against consecutive right indices, including every repetition parameter. [Digits](Digits.lean) proves the 16-bit coefficient stores cannot carry between sites. These are bounds on stored coefficients. The two parameters and the physical counts remain unbounded.
2. [Series](Series.lean) verifies an event list. [Circuit](Circuit.lean) proves the repeated circuit adds n at four central cells and three at each of twelve surrounding cells. The four sites are already positive. Discarding a multiple of n cannot create a false virgin site. [Schedule](Schedule.lean) computes quadratic clocks and affine right-turn counts. [Joins](Joins.lean) checks the new coordinates and all reductions, preserving exact counts on every exterior site.
3. [Clocks](Clocks.lean) combines the [initial schedule](Start.lean), the two transitions ([even](Step0.lean), [odd](Step1.lean)) and the two finishes ([even](End0.lean), [odd](End1.lean)). Stage j = 20 + e + 2u has v = k−j transitions remaining. Every step flips e, increases j by one and decreases v by one with n fixed. The three clocks are 960k² + 1,920k + 3,052 for the initial schedule, 48k² + 96k + 144 per transition and 24k² + 120k + 2,012 for the finish.
4. [Entrance](Entrance.lean) checks every interior cell for prior use and every exterior count against a common packed board, including cells never used by the future square. A finite rectangle test and a proof that the rest of the lattice is clear give the prepared state of the verified east block. [CubicClock](CubicClock.lean) assembles the unbounded entrance.
5. In [Future](Future.lean), every departure in a lifted block lies in the image of the original dependencies. At the end of the block the corresponding raw label is at most seven. Each departure increments it, so every actual read was at most six. This gives step-by-step equality across the two lengths. [Support](Support.lean) and [Area](Area.lean) prove that 402 prior departure sites plus the new head are exactly the visited positions. [Progression](Progression.lean) combines all lengths and the reference.
6. [Measure](Measure.lean) and [Metered](Metered.lean) transport discovery counts and upper bounds on height through every copy of a strip. [Gains](Gains.lean) splits the ninth segment after its first 50 moves and rechecks all 980 reference moves. [Growth](Growth.lean) proves the alternating arrivals and counts. [Limit](Limit.lean) proves the all-times result with the integer formulation that for every positive integer m eventually m times the absolute difference between 6A(t) and t is strictly less than t. The proof brackets each intervening time using monotonicity of the actual visited area.
7. [Controls](Controls.lean) checks deliberately false variants, including an early or late first right, a wrong modulus, a wrong slope, a changed anchor, an exterior increment by a whole modulus, a centre incorrectly reset to zero and read tests valid only at the first parameter.

The parent study's mathematical proof and the two arithmetic checkers remain separate evidence. This supplement supplies a kernel-checked route from the elementary physical move through the infinite growth statement.
