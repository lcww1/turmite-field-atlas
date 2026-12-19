# Four studies following the extended turmite sweep

18 December 2026 · [Starting evidence](https://github.com/lcww1/turmite-field-atlas/tree/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions) · [Formal sweep branch](https://github.com/lcww1/turmite-lean/blob/b540e60e23b4f4d7cb036508c5cb5b643829d8e8/studies/short-sweep/decisions/memory/README.md) · [Highway catalogue](https://github.com/lcww1/turmite-highway-atlas/blob/f669e120368bd1ae0215663f9f342ac2ad85b03b/CENTRAL732.md)

**The longest return can be rare, and an irregular journey can have a predictable ending.** Both facts matter for proving what a turmite will do. The first two studies trace the responsible reads. The next two use physical replay and local proofs to reduce open questions about area growth and highway entrances.

| Study | Main finding | Evidence boundary |
|---|---|---|
| [Memory](memory/README.md) | On two fixed rules, finite starts give bounded, square-root or linear maximum lookback. Rare corner visits set the square-root constants $56\sqrt3$ and 96. | Lean checks bounds under coverage hypotheses. Integer arithmetic and an asymptotic argument supply the sharp constants. |
| [Crossing at 135,608](columns/README.md) | Two visits separate by 49,152 rows. One step on the reference path becomes 132,493 moves. The full read stream and three deviations reconstruct exactly. | Literal blank replay, local Lean proofs and finite first-contact certificates. Future exterior contacts remain open. |
| [Blank LLRR](gaps/README.md) | All 17 measured doubling bands meet the proposed constraints, now through 16,777,215 completed gaps and 629,908,770,019 moves. | Lean proves the implication to a quadratic discovery clock. The band bounds remain conjectural beyond the observations. |
| [Blank entrances](entrance/README.md) | One local obstruction excludes an earlier prescribed high-G entry pattern. Two relocations produce 56 high-G examples with four important exterior sites unpainted. | These examples use 36 painted sites elsewhere. G from a fully blank board remains open. |

## What to inspect first

1. [Memory comparison](memory/rectangle/README.md). For the first outside test, the increasing rectangle of [Victor Lutfalla](https://arxiv.org/pdf/2505.05426) agrees with our 18-letter example in discovery rate and mean normalised age, yet has half the maximum constant. The [pointwise live-site calculation](memory/rectangle/PHASE.md) separates their behaviour even at the same accumulated cost. Native Golly 5.0 matched four physical endpoints of the six-letter case. Population was never used as visited history.
2. [First differing read](columns/replay/events.csv). The old colour change occurs on the preceding crossing, before any turn changes. The local [event proof](columns/replay/Conflict.lean) and [exit calculation](columns/replay/PORTS.md) address distinct questions. In the [21-letter continuation](columns/transfer/README.md), 3,109 previously untimed passages through eight billion steps share four exact terminal read sequences.
3. [LLRR return budget](gaps/returns/README.md). Individual gaps frequently exceed the proposed per-gap amounts. A cumulative reserve explains why this can be affordable. An [additional uninterrupted replay](gaps/checks/continuous.log) matched 4,303 long-gap rows, 25 saved states and the complete final board from the segment calculation.
4. [Forward-ray verification](entrance/checked.csv). Each pair of constructed starts at the same reference uses one primitive word. A [subsequent reference-eleven comparison](entrance/eleven.csv) checked the same entrance filter on another 282 cases, including the new [period-812 catalogue](https://github.com/lcww1/turmite-highway-atlas/blob/613461e3253d3339e61221ae3bad522451c945c9/PERIOD812.md).

## Next proof targets

* For the memory result, certify the remaining seed-to-schedule coverage inside Lean. The existing lower-bound witnesses suffice to prove the growth order. The sharp constants need the full side and corner enumeration.
* For the 19-letter walk, constrain the incoming contacts at the eight-cell gate. Begin with a proof of how the upper excursion regenerates the six inherited sites and two refreshed ones. The timing failure does not disturb that observed exit.
* For LLRR, test a candidate potential against the largest cumulative outward deficit at opening areas 14,864,892 through 14,879,720. The [parallel height study](https://github.com/lcww1/turmite-lean/blob/8f2121aad51cc5d249bf12f24f2e7e6ca3045cf9/docs/llrr_aggregate_heights.md) shows why peaks at nearby cuts need not occur together.
* For the 24-edge family, force additional exterior cells blank around K, then test the resulting entrance histories against one shared cyclic rule.

## Reproduction and provenance

The four directories include method notes, source, summaries and checks. Relative links resolve within the archive. The full calculations require the pinned external repositories and some require long runs. Use fresh working copies. On the research mini, use the installed job launcher with external scratch and output directories. [Memory replay](memory/proof/README.md) · [Crossing replay](columns/replay/README.md) · [LLRR replay](gaps/REPLAY.md) · [Entrance replay](entrance/README.md)

The compact preparations and the earlier numerical inputs derive from the lcww1 studies linked above. The Golly bridge, compiler toolchains and third-party viewer source stay outside the package. The local result archive includes a [SHA-256 manifest](SHA256SUMS). From a freshly extracted copy, run `shasum -a 256 -c SHA256SUMS` to check the files.
