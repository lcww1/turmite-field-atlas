# Rare corner returns set the memory requirement

18 December 2026 · [Overview](../README.md) · [Lean statements and assumptions](proof/README.md) · [Independent rectangle test](rectangle/README.md) · [Pointwise live-site count](rectangle/PHASE.md)

Two literal rules exhibit bounded, square-root and linear lookback as the finite initial paint changes. The longest returns in the square-root examples occur close to corners. They are rare enough to disappear from the limiting distribution, yet lengthen the worst-case window by factors of **14 and 12** compared with the open sides.

| Word | Period 168, eventual lookback 300 | Square-root maximum | Linear maximum |
|---|---|---|---|
| `LLRLRRLLLRLLLLRR` | [51 cells](starts/16-bounded.json) | [1,825 cells](starts/16-sqrt.json) | [49 cells](starts/16-linear.json) |
| `LLRLRRLLLRLRRRRRRR` | [51 cells](starts/18-bounded.json) | [8,801 cells](starts/18-sqrt.json) | [49 cells](starts/18-linear.json) |

All six start at the origin facing north. They use the [previously computed finite preparations](https://github.com/lcww1/turmite-field-atlas/tree/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions/expansion) and the [periodic route library](https://github.com/lcww1/turmite-field-atlas/blob/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions/selection/graph/routes.py). The two 49-cell starts share their grid, as do the 51-cell starts. [Construction and finite path checks](controls.py) · [Log](controls.log)

At departure $t$, let $L(t)$ be the time since the preceding departure at the same cell if the current colour is nonzero. Use zero if the colour is zero or no predecessor exists. Put $M(T)=\max_{0\le t<T}L(t)$. First encounters with initial paint are finite exceptions. The observable recovers a colour from the latest write in a window, defaulting to zero. Equal turns can still reflect different colours.

The period-168 path checks the predecessor gaps on classes modulo the drift. For the 49-cell path use the [relative-age law](https://github.com/lcww1/turmite-field-atlas/blob/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions/expansion/LAG.md) for `LLRLRRLLLRLLRLLRLRLLL`. Its tail above 0.19 has mass 7/100. Taking differences of counts at $T$ and $T/2$ forces a linear gap in the second half of every sufficiently long record. The same argument works for 40 of the 42 archived schedules using an appropriate positive continuity point. The other two are resolved below.

## Sharp square-root constants

| Quantity | 16 letters | 18 letters |
|---|---:|---:|
| Discovery rate | 1/12 | 1/4 |
| Fraction missed by any growing $o(\sqrt t)$ window | 5/12 | 3/8 |
| Largest point in the support of the limiting normalised age | $4\sqrt3$ | 8 |
| Fraction missed exactly at that multiple of $\sqrt t$ | 13/720 | 19/128 |
| **Limit of $M(T)/\sqrt T$** | **$56\sqrt3$** | **96** |
| [Shell certificate](shells.py) | [Data](shell-16.json) | [Data](shell-18.json) |

The [Lean proof](proof/Results.lean) gives upper and lower bounds of the same order under explicit coverage and seed assumptions. The [finite-paint identity](proof/Cuts.lean) counts exactly which writes are still needed across a cut. The coverage checks and the sharp constants below use external integer calculations. The formal result does not certify the optimal constants or every physical step from the seed.

### Accounting for every late visit

Block $m$ takes $F+Jm$ steps. Its start is $T_m=T_0+Fm+Jm(m-1)/2$, with $T_0=0$ for the prepared starts. The pairs $(F,J)$ are $(34944,864)$ and $(841248,18432)$. In the certified coordinates a fixed base point $b$ is shifted by $mr$. A repeated piece at copy $j$ uses $(m-j)r+js$ with $0\le j<m$. Endpoint vectors have coordinates $\pm q$ and agree in one coordinate along a side. Thus each shift has maximum norm $qm$, for $q=6,24$ respectively. The largest base norms are 282 and 1,115.

Give each site a unique shell $n=\lfloor\lVert z\rVert_\infty/q\rfloor$. All events there occur in blocks $m=n+k$ with $|k|\le47$. From shell 500 onwards the finite paint and the exceptional start region are clear. Use the following partition.

1. For an open side, record its normal axis, sign and normal remainder in $[0,q)$, and write the tangent as $-qn+2qh+d$ with $0\le d<2q$. Use $48\le h<n-48$. The normal fixes $k$ and the tangent fixes a copy of the form $h+c$ or $n-h+c$. The code checks that every such copy is present.
2. Assign the preceding and following copies and every fixed piece to corner rays. At either end their sites have the form $mr+b'$ with constant $b'$. Taking the shell quotient fixes $k$ and gives the canonical location $nr+u$. The program checks that the signs are stable, that the shell is correct and that these sites never enter a side strip. The end-copy counts and the interior count add to the full repetition count.
3. For each departure, subtract $T_n$. The rest is $An+Ch+I$, with $C=0$ at corners. Sort each site's events and verify every consecutive difference is positive at both ends of the strip at 500 and has nonnegative slope along both ends thereafter. This proves the order for every later shell. Check literal old-colour rank, shorter-word turn and zero flags. Treat wrapped zero reads separately for each alphabet.

| Rate | Open-side classes | Corner rays | Open-side maximum gap | Corner maximum gap |
|---|---:|---:|---:|---:|
| 1/12 | 72 | 6,639 | $144n-688$ | $2016n-964$ |
| 1/4 | 4,608 | 444,576 | $768n+1196$ | $9216n+8500$ |

The maximum formulas in this table are eventual affine maxima. For the first corner maximum one witness is $(6n-61,-6n-5)$, and for the second it is $(24n-254,-24n-23)$. Every shell has one. Since $t=(J/2)n^2+O(n)$ uniformly, bounding the last possible shell and taking a witness from the last completely covered shell squeeze the running maximum to the stated limit. The same constants apply to the original switched schedules, with a finite clock offset.

### Distribution and threshold

Among the leading coefficients of the open-side lags, 504 of 864 are zero for the first rule, 288 range uniformly from 0 to 144, and 72 equal 144. For the second, 11,520 of 18,432 are zero and 6,912 equal 768. Divide by $\sqrt{J/2}$ for the time scale. The spatial sums are Riemann sums in $h/n$. Corner contacts per shell are bounded independently of $n$, and the unfinished shells contribute $O(n)$ out of $\Theta(n^2)$ terms. The zero-slope interior gaps are bounded. These facts give the stated growing-window miss fractions.

At an atom with slope $a$, write the lag as $an+i$ and the ending clock as $T_n+An+Ch+I$. The strict comparison is $J(an+i)^2>2a^2t$. Quadratic terms cancel, leaving an affine function of $n,h$. Measure the interval of $h/n$ where it is positive, using the constant term when both coefficients vanish. This resolves the equality cases beyond weak convergence. The JSON tables also report integer counts restricted to those atom classes for increasingly large shells. At moderate times the intercepts matter appreciably.

[Independent direct scan](direct.cpp) reads the literal schedule digits without importing the piece decoder, visits the physical sites in time order, and uses the previous timestamps to measure lags. At shells 500, 501, 513 and 1,024 for both rules it matches every predicted site count, total lag and maximum. [Measured rows](direct.csv) · [Comparison](direct.py)

## Equal discovery rate and mean, different memory

Victor Lutfalla's [increasing rectangle](https://arxiv.org/pdf/2505.05426) and our 18-letter preparation both have discovery rate 1/4 and normalised mean age 3. Their maximum constants are 48 and 96. The rectangle's live count, divided by $\sqrt t$, oscillates from 2 to 4. The 18-letter ratio tends to 3. See the [physical and Golly checks](rectangle/README.md) and [phase argument](rectangle/PHASE.md).

![Strict tails and pointwise live-site requirements](rectangle/comparison.png)

## Reproducing the shell calculation

Use Python 3.11+, a C++17 compiler and a fresh copy. Point `D` to the [decisions directory](https://github.com/lcww1/turmite-field-atlas/tree/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions) and `tmp` to a fresh working directory. The proof and rectangle folders have separate replay instructions.

~~~sh
python3 -B controls.py "$D"
python3 -B shells.py "$D"
clang++ -O3 -std=c++17 direct.cpp -o "$tmp/direct"
python3 -B direct.py "$D" "$tmp/direct"
~~~
