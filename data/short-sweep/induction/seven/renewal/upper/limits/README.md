# How many useful writes can a gap supply?

Assume a finite-seed LRL walk whose late nonzero returns stay within radius seven in maximum norm. Take the direction of greatest drift as east. The following bounds apply sufficiently far along the resulting translating tail. They also apply to a repeated word such as LRLLRL, counting colours after projection modulo three.

Write tᵢ for the last eastward arrival into column i. At tᵢ an *active site* has nonzero paint and will actually be read at or after that clock. Use the [earlier counting convention](https://github.com/lcww1/turmite-field-atlas/tree/7f6fd5ed75eaabcf2ef860d3873551f904a84032/data/short-sweep/induction/seven/renewal).

* Sᵢ counts active sites at tᵢ.
* Cᵢ counts those used during the gap from tᵢ through tᵢ₊₁−1.
* Bᵢ counts sites written during that gap and active at tᵢ₊₁.

A site can count in both Cᵢ and Bᵢ. The unchanged sites give the identity Sᵢ₊₁ = Sᵢ − Cᵢ + Bᵢ.

## Upper bounds

The [paired searches](counts.csv) give the following ceilings for any allowed stock. They need only the [prior lower bound of fifteen](https://github.com/lcww1/turmite-field-atlas/tree/dffa023963f680c54703771746c6813aec3dae0e/data/short-sweep/induction/seven/quota14/) on the stocks at both ends.

| Cᵢ | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Bᵢ at most | 2 | 4 | 9 | 9 | 15 | 18 | 21 | 24 | 27 | 30 |

In particular, **Bᵢ ≤ 3 Cᵢ when Cᵢ ≤ 10**. Zero consumption is impossible. The first two turns would both be L and the ant would exit west. For Cᵢ ≥ 11 and any bounds m ≤ Sᵢ, Sᵢ₊₁ ≤ M, the balance gives Bᵢ ≤ Cᵢ + M − m. Thus

    Bᵢ / Cᵢ ≤ max(3, 1 + (M−m)/11).

At m = 15 and M = 56 the factor is 52/11. At m = 16 it becomes 51/11. This limits the amplification of a gap's **own consumption**. It does not give the upper bound on mean B needed to contradict 92/13.

**With at most sixteen active sites at the start**, Cᵢ ≤ 6 forces Bᵢ ≤ 7. Thus a gap supplying eight or more must consume at least 7 sites or begin with more than sixteen. This leaves the large-consumption case open. The [prepared example](witness/) demonstrates the difficulty. There a single gap consumes and supplies eight sites with sixteen active at each provisional entrance. The path later fails the radius test.

### How many supplies must be used within two gaps?

Let a translating period advance D columns. Count U = Σ Bᵢ useful supplies in this period, and group them by the number q of successive entrances at which each write remains active. A supply written in gap i and consumed in gap i+q contributes to L_q. The [seven-gap turnover argument](https://github.com/lcww1/turmite-field-atlas/tree/7f6fd5ed75eaabcf2ef860d3873551f904a84032/data/short-sweep/induction/seven/renewal/) gives 1 ≤ q ≤ 7.

    Σ L_q = U,         Σ q L_q = Σ Sᵢ.

The second equality counts each active entrance for each individual write. Sum over many full periods and divide by their number. Only the first and last seven entrances can have boundary corrections, bounded independently of the number of periods. In particular

    L₃ + … + L₇ ≤ (Σ Sᵢ)/3,
    L₁ + L₂ ≥ (3U − Σ Sᵢ)/2.

If the **mean** active count is at most 16, at most 16D/3 supplies last three or more entrances. Combining the second inequality with U ≥ 92D/13 forces at least **34D/13 short supplies**, or at least 17/46 of all useful supplies, to be used in one of the next two gaps. This condition concerns a hypothetical periodic regime. No upper bound of 16 on the mean stock is assumed elsewhere.

### Comparison with the earlier fifteen-site threshold

The rows with `stock_cap=15` test the method using only the earlier threshold. They provide an independent local restriction without requiring any stronger result on Sᵢ. If Sᵢ = 15, the checks give Bᵢ ≤ 7 whenever Cᵢ ≤ 7. They also exclude each Cᵢ from 8 through 11. Indeed Sᵢ₊₁ ≥ 15 requires Bᵢ ≥ Cᵢ in this case, and the searches rule out that possibility for those values. Under this weaker baseline a hypothetical run at constant fifteen would therefore need a replacement of at least 12 in every thirteen consecutive gaps. This follows by combining the above exclusion with the earlier strict prefix excess.

## Why the search tests actual future use

For each row take c = `consumed`, b = `forbidden_supply` and s = `stock_cap`. The hypothesis to exclude is

    Cᵢ = c,   Bᵢ ≥ b,   15 ≤ Sᵢ ≤ s,   Sᵢ₊₁ ≥ 15.

Setting s to 56 covers the entire range. Active sites lie in seven columns with at most eight per column. The incoming point and the earlier of any two first reads lie in the tested history of the later one.

1. Translate tᵢ to the arrival at (0,0) from (−1,0), with all earlier starting paint strictly west of the cut. Explore paths staying in x ≥ 0. A first query can read any of the three colours consistent with the [original parity and radius tests](https://github.com/lcww1/turmite-field-atlas/tree/dffa023963f680c54703771746c6813aec3dae0e/data/short-sweep/induction/six/). Charge one for each nonzero first query, up to c. A repeat must use the actual last write. An out-of-range nonzero closes a branch.
2. At **every** eastward entrance into x = 1 after c charges, also consider this to be tᵢ₊₁. Continue the original search separately, since this crossing might only be temporary. At least 15−c sites must have been carried untouched. These are still unseen, in columns 1 through 6, and within seven of every earlier position. Reject an entrance without enough possibilities.
3. Mark the actual nonzero last writes since tᵢ that can still supply a future read. They must lie in columns 1 through 7, since the position just before tᵢ₊₁ was in column zero. Each has stayed within radius seven since its last write. Do not count it as supplied yet.
4. Continue with x ≥ 1, keeping the whole tape, the first entrance's parity constraints and the departure histories. Allow a total of at most s nonzero first contacts since tᵢ. Count a marked site towards B only at its first query after the second entrance. Drop a pending site as soon as the walk leaves its radius-seven square. Close this trial if the confirmed and pending supplies together fall below b.
5. Stop the trial on reaching x = 21. By then a last write active at either entrance must have been used. Otherwise its later nonzero first read would include x = 21 in its return, over seven columns from the site. The initial first-contact tally is now Sᵢ and the confirmed supplies give Bᵢ. If the tested inequalities and the balance allow this arrival, the checker aborts. A time or panel guard also aborts. The depth 21 is just a test location that a translating tail would reach.

The two implementations use different representations. [lines.cpp](lines.cpp) tracks visits to lines eight units away and maintains a forest of parity potentials. It identifies a confirmed supply by the last departure clock and numbers pending sites using column and row modulo eight. Two pending sites in a column must lie within seven rows of each other. [epochs.cpp](epochs.cpp) counts outward steps, updates explicit parity components and assigns consecutive bits to pending sites. It confirms supply by removing the corresponding bit on first contact. Both are adaptations of the earlier [single-gap tests](https://github.com/lcww1/turmite-field-atlas/tree/7f6fd5ed75eaabcf2ef860d3873551f904a84032/data/short-sweep/induction/seven/renewal/pressure).

## Reproduction

The numerical searches are external to Lean. Use Python 3 and a C++17 compiler. The default checks the table, replays the prepared example and compares both programs on small controls. The full command reproduces every row twice.

    python3 -B verify.py
    python3 -B verify.py --full --jobs 4

The CSV counts in-bounds calls before a proposed crossing, trials passing the initial carry and supply tests, and calls during those trials. The last two columns record the largest first-stage clock and the largest relative clock in a trial still meeting its potential supply threshold. Clock zero at each stage is the arrival. A row with no trials reports zero for the second clock. The two programs agree on all fields. The four additional controls in the verifier also passed address and undefined-behaviour sanitizer checks. These are upper bounds. The calculations do not claim attainability of their endpoints.
