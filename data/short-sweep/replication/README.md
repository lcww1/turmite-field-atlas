# The 50th short highway and the area forecasts

15 December 2026 · [Illustrated study and all 69 walks](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/replication/) · [Highway record](https://lcww1.github.io/turmite-highway-atlas/sweep.html#LRRLRLLR) · [Formal proofs](https://github.com/lcww1/turmite-lean/tree/311e11f12348f532ba13474dce2472d72ba96df5/studies/short-sweep)

At two trillion moves 91 short walks met the compact criterion. The [first 22](../eight-trillion/) stayed compact. Among the 69 remaining starts, one escaped into a verified highway and another reached the two-billion-site guard. That leaves 89 direct compact finishes across the two panels. A separate continuation of the stopped walk also met the compact criterion.

- [The independent exit proof](exit/) establishes the least period, three onset clocks and exact future areas of `LRRLRLLR` from the measured field. The [separate replay from blank](reserve/blank/run.log) agreed with the original state at all three full checkpoints. The [Lean proof](https://github.com/lcww1/turmite-lean/tree/311e11f12348f532ba13474dce2472d72ba96df5/studies/short-sweep/exit) identifies which conditions on the entrance and visited sites are needed.
- [Forecast comparison](reserve/) gives the original predictions, signed errors, cycle weights, deletions and the effect of the site limit. The original advantage of ⅔ reversed. Among 67 compact survivors, the pooled forecast missed by 0.3156% on average against 0.3838% for ⅔. The alternative panel count is a post hoc sensitivity calculation.
- [The gap-four test](gap-four/) is a separate sample of longer words. It overturned a proposed boundary, produced three [expanding-square constructions](gap-four/SQUARE.md) and documented a [3.674-trillion-move wait for one new site](gap-four/CENTRE.md). The two unreflected square results have [Lean proofs from blank](https://github.com/lcww1/turmite-lean/tree/311e11f12348f532ba13474dce2472d72ba96df5/studies/short-sweep/squares).

[![The transition to a translating path](reserve/analysis/exit.png)](exit/)

## Reproduce

In a fresh checkout run the following from this folder with Python 3.11 or later and NumPy. These checks use portable records. The large binary simulation checkpoints stay outside the repository. Assertions must be enabled.

~~~sh
shasum -a 256 -c SHA256SUMS
(cd exit && python3 -B verify.py entrance.json)
(cd reserve && python3 -B analysis/src/review.py 8)
(cd reserve && python3 -B analysis/src/independent.py analysis/tables)
(cd reserve && python3 -B analysis/src/supplement.py)
(cd reserve && python3 -B analysis/src/transfer.py --check)
(cd reserve && python3 -B analysis/src/panels.py --check)
(cd reserve && python3 -B analysis/src/onset.py analysis/exit/blank-tail.zlib)
python3 ../../../tools/build_replication.py --check
~~~

The [growth audit](gap-four/REPRODUCE.md) has its own source archive and requires fresh scratch space. The [onset audit](exit/Reproduce.md) and the [forecast protocol](reserve/freeze/PROTOCOL.md) describe the simulation and evidence boundaries. The [previous 22-word design](../eight-trillion/depth/analysis/reserve/) is retained as published.
