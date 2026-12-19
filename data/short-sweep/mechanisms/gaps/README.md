# LLRR through a complete doubling of the explored area

18 December 2026 · [All 17 bands](data/bands.csv) · [Continuation intervals](data/parts.csv) · [Return argument](returns/README.md) · [Reproduction](REPLAY.md)

**Both proposed inputs to the quadratic clock bound survived the new band.** A literal replay from the archived blank LLRR trajectory reached the boundary after 16,777,215 completed discovery gaps at step 629,908,770,019. The ant faced west at (−32, 2,429). The cell under the head was still virgin. There had been 1,239,353,332 completed north-facing returns to the origin.

The 250-billion-step record ended midway through a gap. Reopening it at step 249,918,631,095 supplied the missing first part. The gap at area 9,780,368 closed at step 250,004,938,302 with 288,144 returns. The extension contains **6,996,848 newly completed gaps**, of which **5,182** were long. A long gap has more intervening departures than cells already discovered at its opening.

## The prospective comparison

For every doubling band $N$ through $2N-1$, keep only long gaps. Let $w$ be the longer bounding-box side at opening and $H$ the [terminal directional count](https://github.com/lcww1/turmite-field-atlas/blob/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions/gaps/Terminal.md). Write $P=\sum(H+2w)$ for the aggregate traffic. The fee entered into the discovery-clock proof is $F=\sum 2w(H+2w)$.

| Band N | Long gaps | Max w² / N | P / N^(3/2) | F / N² |
|---:|---:|---:|---:|---:|
| 128 | 6 | 2.53125 | 0.303835 | 0.916504 |
| 4,194,304 | 4,032 | 2.91062 | 0.080541 | 0.239103 |
| 8,388,608 | 6,342 | 2.913849 | 0.077562 | 0.230265 |
| Sufficient ceilings | | 4 | 0.375 | 1.5 |

[Traffic.lean](proof/Traffic.lean) proves that the first two bounds imply the third and gives the conditional clock result $c_M\le4M^2$ for $M\ge128$. Its premises include a valid decomposition into gaps, an initial allowance and bounds on **all** later doubling bands. These calculations add one empirical success to the 16 bands used to choose the test. They do not imply the universal premises.

The [initial protocol](plan.md) predates the new measurements. The last band already had 1,160 long gaps in the earlier study. New terminal data begin at 9,780,368. An independent overflow study had already observed the opening and closing clocks through 10,877,627 completed gaps, and a separate concurrent run reached 11,909,107. [The interval table](data/parts.csv) separates these ranges, including the remaining 3,517 long gaps after the 350-billion cutoff. Local [timestamps](plan.utc) record sequencing only.

## What the returns reveal

An additional [test](return-plan.md) arose from the older band totals while the continuation was underway. Let $R$ count north-facing returns inside long gaps only. Sum eastward traffic on column zero into $X_*$. Sum the outward excess, twice the span and any southward imbalance on the return row into $Z_*$. Lean proves $P=R+X_*+Z_*$ in the aligned, reflection-invariant setting. The negative-imbalance adjustment was zero in every measured long gap.

| On the final band | Observed | Sufficient ceiling |
|---|---:|---:|
| X* / R | 1.433557 | 1.5 |
| Z* / R | 1.213102 | 1.5 |
| R / N^(3/2) | 0.021269 | 0.0625 |
| P / R | 3.646658 | 4 |

These tests hold across all 13 measured bands starting at 2,048. They would suffice for a fee of at most $N^2$ on every such band given the width hypothesis. On the separately recorded suffix beginning at 12,500,001, the two ratios were 1.434516 and 1.211685. This suffix is only part of a band.

**Cancellation matters.** In the final band 943 individual long gaps exceeded the eastward allowance and 3,090 exceeded the other allowance. The largest respective deficits over any contiguous interval were 15,296 and 1,947,924. A running reserve of $N$ on each side therefore covered every deficit in the band. This last diagnostic was exploratory. [The return proof](returns/README.md) explains why allowing the reserve still recovers the original clock estimate. [Individual counterexamples](data/exceptions.csv) show why a per-gap approach would be too strong.

## Evidence and next question

* [Physical continuation](data/long.csv) and [final restart state](data/final.bin.gz). An independently implemented reflected-lap splitter supplied 22 predicted states. All matched the literal walker byte for byte by complete state hash. [Anchor ledger](data/anchors.csv)
* [Overlap check](checks/overlap.log) across all 1,097,260 prior extension gaps, including 11,753 positive-overflow records with matching opening clocks, closing clocks and return counts. Full states matched at 250, 300 and 350 billion moves.
* [Direct proof](proof/kernel.log), [return proof](returns/kernel.log) and [finite arithmetic audit](returns/census.log) with Lean 4.34.1 and kernel replay. The arithmetic audit concerns the extracted band totals. Physical simulations and extraction remain external.

A particularly narrow next target is the terminal outward reserve. Seek an observable bounded by $N$ whose change can pay $2Z-3r$ in a long gap with $r$ returns. Test any candidate against the maximal excursion from areas 14,864,892 through 14,879,720 before attempting an invariant. The separate problem of bounding the number of returns on long gaps also remains open.
