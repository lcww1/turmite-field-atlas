# A different memory law at the same discovery rate

18 December 2026 · [Forecast](forecast.md) · [Pointwise live counts](PHASE.md) · [Integer classes](classes.csv) · [Verification results](run.txt)

Victor Lutfalla’s [*Sideways on the highways*, Theorem 1 and Figure 3](https://arxiv.org/pdf/2505.05426) gives the LLRRRL increasing rectangle. His [interactive example](https://lutfalla.fr/ant/highway.html?antword=LLRRRL&t=rectangle) supplies the finite start. The rectangle, its four circuits, the revolution length and diagonal displacement are his results. The comparison here concerns the ages of successive reads in that example.

**The strong transfer prediction failed.** The rectangle and the Atlas 18-letter prepared walk both discover new sites at limiting rate 1/4. They have the same leading average age. They differ in which reads are old, how old the worst return can be and how much of the previous board is needed at different points in a revolution.

Use the gap $L(t)$ to the previous departure at the same site for nonzero reads. Use zero on other moves. For a uniform integer time $0\le t<T$, assign zero to the statistic at time zero. Write $M(T)$ for the largest such gap before $T$ and $D_u$ for the number of currently nonzero sites the future will read, including a read at the cut.

| Property | Lutfalla’s LLRRRL | Atlas 18-letter preparation |
|---|---:|---:|
| Limiting law of $L(t)/\sqrt t$ | $1/4$ at zero, $3/4$ at 4 | $5/8$ at zero, $3/8$ at 8 |
| Mean of the limiting law | 3 | 3 |
| Strict tail at $4\sqrt t$ | 3/8 | 3/8 |
| Limit of $M(T)/\sqrt T$ | 48 | 96 |
| Limit points of $D_u/\sqrt u$ | Entire interval $[2,4]$ | 3 |
| Limit of $\sum_{u=1}^T D_u/T^{3/2}$ | 2 | 2 |

See [the 18-letter computations](../shell-18.json) and [the phase calculation](PHASE.md). Testing only the strict threshold 4 would miss the difference. A threshold of 2 separates limiting missed fractions 3/4 and 3/8. The forecast was recorded after reading the construction and before extracting the trajectory. This was an internal prospective comparison on one selected example, without external preregistration.

![Limiting strict miss fractions and live-site counts for the LLRRRL rectangle and the 18-letter control](comparison.png)

The left panel uses positive window coefficients. Open endpoints belong to the series in their own colour only. The rectangle has zero limiting tail for every coefficient above 4, including 8. The right panel gives the pointwise asymptotic profile. [Figure code](figure.py) uses Matplotlib 3.11.2 and the accompanying integer tables. Run it in fresh scratch space to regenerate the PNG.

## Verifying the schedule

I extracted the named JSON literal from the [author’s preset file](https://lutfalla.fr/ant/js/highway.js) using the [importer’s coordinates](https://lutfalla.fr/ant/js/json_import-export.js) and the [site’s turn convention](https://lutfalla.fr/ant/js/gl_ant.js). A source cell with indices $i,j$ becomes $(i-14,8-j)$. The head starts north at the origin on an unbounded lattice. The word and phase are literal. There are 103 painted sites before any movement.

The [checker](rectangle.py) starts from the finite board and extracts the first two revolutions. Split the initial 600 reads at the 16 offsets in [the log](run.txt). Insert at each cut $n$ copies of the corresponding eight reads from the next revolution. A repeated piece restores the heading. Its displacement takes the shift vector to the next corner of the square with coordinates $\pm2$. The complete block translates by $(2,2)$, so

$$T_n=64n^2+536n,\qquad T_{n+1}-T_n=600+128n.$$

This gives a proposed infinite itinerary. To certify the read values, the checker orders **every** departure at each site using the following finite partition.

1. Let $m$ index a revolution. Its fixed points have form $v+mr$ and its copies have form $v+(m-j)r+js$ with $0\le j<m$. Coordinates of $v$ are bounded in magnitude by 16. The shift has infinity norm $2m$. For sites of radius below 128 only revolutions before 72 can contribute. The literal comparison covers all those revolutions.
2. For larger radii put $\|z\|_\infty=2n+a$ with $a=0,1$ and $n\ge64$. Each revolution touching $z$ is $m=n+k$ with $|k|\le8$. On the upper side write $z=(2n+a-4h-b,2n+a)$ with $b=0,1,2,3$ and $0\le h<n+\mathbf1_{b<2a}$. Rotate by successive quarter turns for the other sides. This includes the first corner of each side and excludes its last one.
3. For $16\le h\le n-16$ the site is beyond the reach of the adjacent sides. On the upper side the equation for the normal coordinate fixes $k=(a-v_y)/2$. The tangent fixes $j=h+(v_x+2k-a+b)/4$. The checker keeps exactly integral solutions and verifies the copy bounds at both ends of the interval.
4. The two remaining strips are fixed lists of offsets $d$ from a corner $nR$. Only fixed pieces at $R$ and side pieces incident to $R$ can contribute, because the other pieces differ in the sign of a fixed coordinate. Solve $d-v=kR+\ell(S-R)$ for the neighbouring corner $S$. Depending on orientation, $\ell$ is either $j$ or $m-j$. The checker handles the strict and inclusive endpoint inequalities separately. For fixed pieces the equation is $d-v=kR$.
5. For each site family, sort by block, part and copy time. Every time has form $T_n+An+Ch+I$, with the tangential term absent on a corner ray. The coefficient $C$ is common to all visits to any given family. The checker proves strict order for all $n\ge64$ by testing successive slopes and values at 64. At each such remote site the ordered reads must be $0,1,\ldots$ modulo 6. They are. Combined with the finite inner region and the checked motion of each link, induction on absolute time identifies the proposed itinerary with the literal walk.

These are arithmetic checks plus a mathematical argument. The infinite rectangle verification is separate from the conditional Lean theorems for the longer words.

## From the itinerary to the limiting law

The interior contributes 32 classes of four visits per layer parameter, each repeated $n-31$ times. The 4,216 remaining events per layer come from the bounded corner strips. All ring sites have at least one visit. Summing full rings and using the eight-block overlap bound gives $16n^2+O(n)$ visited sites at $T_n$, hence discovery rate 1/4.

The 128 interior coefficients include 32 first reads and 96 lags of form $32n+d$. Since the clock is $64n^2+O(n)$, the two atoms are zero and 4. The $O(n)$ corner, initial and partial-block terms through a horizon of order $n^2$ have vanishing frequency. They still matter for the maximum.

At the strict threshold 4, squaring gives

$$(32n+d)^2-16t=16n(4d-536-A-8h/n)+d^2-16I.$$

The 96 nonzero classes split evenly. In 48 the integer $4d-536-A$ exceeds 8, and in 48 it is negative. This proves the limiting strict fraction $48/128=3/8$ directly. The limiting law alone does not settle this question at an atom.

**The longest leading gap** occurs at $(2n-13,2n)$ for every $n\ge64$. The first two visits are $T_n-608n-1043$ and $T_n-224n-607$, with old colours 0 and 1. Their difference is $384n+436$. The [full class list](classes.csv) has maximum slope 384. All times in a layer are $64n^2+O(n)$ uniformly, and the witness recurs in every layer. Thus $M(T)/\sqrt T\to384/8=48$ for arbitrary integer horizons.

## Independent checks and reproduction

The literal program compared 1,001,880 successive reads, including 121 complete revolutions. It compared all ordered visit clocks and old colours on the three complete ring pairs indexed by 64, 77 and 100. Pinned Golly 5.0 matched the complete current board, head and clock at 600, 1,328, 36,320 and 1,000,000 physical steps. No visited-history or read-age claim comes from Golly population. The independently simulated endpoint checks concern the present state only.

The [replay script](replay.sh) accepts the [pinned decisions tree](https://github.com/lcww1/turmite-field-atlas/tree/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions), a local copy of the author's preset file, a new working directory, and optionally the root of the Golly bridge. The saved download must have the [recorded SHA-256](run.txt). It is parsed as data. Neither the source JavaScript nor the source grid is bundled. Here is a research launcher payload for a fresh external workspace.

~~~sh
curl -fL https://lutfalla.fr/ant/js/highway.js -o "$WORK/highway.js"
bash "$RECTANGLE/replay.sh" "$DECISIONS" "$WORK/highway.js" "$WORK/results" "$BRIDGE"
~~~

Omit the last argument where the bridge is unavailable. When present, the script uses copies of the bridge modules and fresh rule and endpoint directories. It checks equality of the full states and reproduces the logged digests. All four numerical tables are compared byte for byte in either mode.
