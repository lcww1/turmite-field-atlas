<section id="family">

<div class="kicker">An infinite family · Lean 4.34.1</div>

## One rule, infinitely many least periods

On a blank grid the eight-letter ant `LLRLRRLR` takes a [period-1,000 highway](https://lcww1.github.io/turmite-highway-atlas/index.html#LLRLRRLR). A different starting board can change what happens. For **every integer k ≥ 0**, we can mark finitely many cells so the ant translates **two cells west and two north every 272 + 64k moves**. That is its least period, even if we ignore an arbitrary initial segment of the path.

[Gajardo, Lutfalla and Rao](https://arxiv.org/abs/2409.10124) established an infinite family for `LLRLRL`. Their discussion after Table 1 points to `LLRLRRLR` as another candidate on the evidence of simulations. The construction below supplies a proof for that candidate. It also works for any rule whose cyclic repetition begins with `LLRLRRLRL`.

LAB

### Where the extra moves came from

We were looking for a particular [272-turn highway](https://lcww1.github.io/turmite-highway-atlas/sweep.html#LLRLRRLRLRR) among longer rules. Trial 41-1 found a different one. Its positions begin repeating after 786,325,939 moves on blank, and its heading and read colour join one move later. A complete circuit takes 336 moves.

Place the head at the origin at the start of that circuit, keeping north fixed. Give each site a height equal to its east coordinate plus its north coordinate. The ant crosses the boundary above height 5 sixteen times. At the boundary above height 9 it makes the same crossings, in the same order, four cells further north.

That gives two matching joins. Connecting the lower excursions of the first cut to the upper excursions of the second recovers the target exactly, starting 49 moves into its turn cycle. Putting back one strip restores the observed 336 moves. Each further copy adds 64 moves.

### Why the construction lasts

The overall drift preserves height. This lets us verify the visits to each diagonal separately. Inserting a strip keeps the chronological visits on every old diagonal and copies four diagonals whose reads already work. At most nine departures are needed at any site. On the eight-letter rule the ninth turn uses the first letter again.

Only finitely many cells need marks. For the examples above, give each future site the colour that it would have acquired from previous passages of the same highway. On its diagonal count the events in one circuit with smaller east coordinate and matching east parity, then reduce modulo eight. Beyond the overlap with past passages the count vanishes.

A shorter eventual period would give the same velocity. Because the displacement is (−2, 2), the only possible shorter fundamental period would have half the length and displacement (−1, 1). But at the lowest height, −6, the ant only occupies odd east coordinates. That half-shift would require an even one.

The Lean kernel checked the construction for all k, including physical movement, reads, finite support, translation and leastness. The proof is independent of the blank simulation that suggested it. A second generator and two independent engines, Golly 5.0 and the pinned CPU implementation, agreed on 96 finite states for eight choices of k up to 64. No priority claim relies on this literature comparison.

</section>
