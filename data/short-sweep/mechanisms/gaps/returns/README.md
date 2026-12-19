# A clock bound in terms of returns

[Extension](../README.md) · [Lean source](Returns.lean) · [Replay log](kernel.log) · [Measured band totals](../data/bands.csv)

The physical estimates use the return edge from $(0,-1)$ to $(0,0)$ and northern orientation. The starting symbol field is block aligned and invariant under reflection about $y=-1/2$. This includes blank LLRR.

## Counting visits to the gate

Let $r$ count completed north-facing returns in a discovery gap, $V$ count the vertical departures on row $y=-1$, and $z$ equal north minus south on that row. The [origin-row theorem](https://github.com/lcww1/turmite-lean/blob/586cc168eaf5ebb3cb043267c010e3a5082232a6/TurmiteLean/Parity/OriginRow.lean) says every northern departure on that row uses the gate. Each one completes a canonical lap. Therefore $V+z=2r$, even on an interval starting and ending partway through laps.

The larger of the two directional counts on the row is

$$K=(V+|z|)/2=r+\max(0,-z).$$

The theorems `gate_difference` and `gate_cost` prove these identities for physical traces. The second explains precisely what must be paid if the return row ever acquires a southward imbalance.

## The three sufficient conditions

Count long gaps only, with opening areas $N\le m<2N$. Use the [terminal estimate](https://github.com/lcww1/turmite-field-atlas/blob/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions/gaps/Terminal.md). For one gap, $w$ is the opening span, $X$ counts eastward departures on column zero, and $Y$ counts outward terminal excess on the other prescribed lines. Put $Z=Y+2w+\max(0,-z)$ and $R=\sum r$. The band traffic used by the [direct proof](../proof/Traffic.lean) is

$$P=\sum(H+2w)= R+\sum X+\sum Z.$$

Three inequalities would suffice.

$$2\sum X\le3R,\qquad 2\sum Z\le3R,\qquad 256R^2\le N^3.$$

The first two control the price per completed return over a band. The third limits the number of returns that accumulate on long gaps. Together they give $P\le4R\le N^{3/2}/4$. If $\max w^2\le4N$ also holds, the entire band costs at most $N^2$. These are `traffic_identity`, `return_traffic` and `return_charge`. The conditional theorem `return_clock` uses the direct bound below 2,048 and the return tests from 2,048 onwards, with the stated base and physical gap premises. The claim for all later bands remains open.

## A local test that allows an additive reserve

The lower powers of two make a useful stress test. At $N=2{,}048$ the second aggregate comparison has only 46 units left, and a partial interval uses 1,342 units beyond what its own returns pay. Demanding a bound without any carry at every gap loses the cancellation between intervals.

Starting at $d=0$, update $d\leftarrow\max(0,d+2f-3r)$ after each long gap, separately for $f=X$ and $f=Z$. By induction, $d$ is the largest excess on a suffix ending here, counting the empty suffix. Its maximum over the band is therefore the largest excess on **any contiguous interval** in the band. Zeros on short gaps can be retained or skipped. The maximum for each side and the areas achieving it are given in the debt columns of [bands.csv](../data/bands.csv). This test was devised after examining earlier bands and part of the new continuation.

If each running value stays at most $N$, summing gives $2\sum X\le3R+N$ and $2\sum Z\le3R+N$. With the same return bound, these yield

$$64 P^2\le64(4R+N)^2\le2048R^2+128N^2\le9N^3$$

for $N\ge128$. This recovers the original fee allowance $3N^2/2$. The Lean results `fits_sum`, `reserve_traffic` and `rolling_band` connect this running test to the physical fee sum. An inductive proof could use a bounded potential for each side to pay the net excess from one return to the next. It could also pay the two totals directly without controlling all subintervals.

[The extracted census](Census.lean) checks exact inequalities on the numerical summaries. Its [kernel replay](census.log) is separate from proving that the walker creates those summaries. See the [reproduction guide](../REPLAY.md).
