# Twelve long trips and a return to the marker

Liam Welsh (lcww1) · 24 December 2026 · RLLLLRRRRR

[Read the illustrated study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/returns-23t/) · [Interactive replay](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/returns-23t/report/inspect.html) · [Paper](publication/TwelveTrips.pdf) · [Lean proof](publication/lean/TwoCells.lean)

From blank, a run of long first returns to the north-facing home pose can last at most twelve trips. The bound is attained at 388,970,720 moves. The [paper and standalone verification](publication/) distinguish the universal proof, the finite attainment calculation and the search for the first example.

The [23-trillion report](report/) records a different question. How does a previously isolated route reconnect to home? The [marker](report/notes/connection.md) reappeared twice after over twelve trillion moves. The [centre](report/notes/centre.md) reappeared ten moves from the predicted approach. Two read digits differed from the conditional forecast and all thirteen turns agreed. Side 153 remains an open test.

## Reproduce the observations

- Run `python3 -B verify.py` inside [publication](publication/) for the theorem examples. The README there includes Lean and C++ instructions.
- Run `python3 -B relay.py` and `python3 -B centre_hit.py` inside [report/witness](report/witness/) for the marker and centre. See [all proof assumptions](report/lean/).
- The [release](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-returns-23t-20261224) includes the full report with the raw ledgers, the standalone paper, the short examples and the combined Lean checks. Verify the four downloads against [SHA256SUMS](SHA256SUMS). Run `sh report/verify.sh` from a fresh extraction of the full archive. The raw files are distributed in the release only.

Thanks to [Tim McNamara](https://github.com/timClicks/turmite-autoresearch) for the slow-grower census. See the [earlier trillion-move study](../trillion-r10/) for the initial crossings.
