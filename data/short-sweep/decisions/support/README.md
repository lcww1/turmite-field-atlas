# Exact memory in the two single-right constructions

The rule is n − 2 left turns, one right, then one left, with n ≥ 7. D is the least eventual lookback that covers every nonzero read with a previous departure at the same site, measured in physical moves. It is a property of the literal colour encoding. The [two templates](https://github.com/lcww1/turmite-lean/tree/56b2de7639d43bfc49d7fc929bc225a9afd0a76f/TurmiteLean/Highways/SingleRight) take either 21 or 29 right turns per half. These give two routes to a linear memory law, contrasting with the quadratic growth of the moving-gap construction.

| Family | Two-block length | Minimum D over splits | Maximum D over splits |
|---|---:|---:|---:|
| Ordinary, 21 rights per half | 56n − 52 | 32n − 28 | 48n − 60 |
| Exceptional, 29 rights per half | 80n − 68 | 44n − 32 | 52n − 72 |

Both extremes are attained in each construction. This concerns the allowed splits. The natural blank walk selects only one outcome for each word. The two-block length need not be least when the halves agree, which is possible in the 21-right family. The class-key method permits nonminimal periods.

**Consequence for the entire infinite tail of the blank-start classification.** [BlankTail.lean](https://github.com/lcww1/turmite-lean/blob/56b2de7639d43bfc49d7fc929bc225a9afd0a76f/TurmiteLean/Highways/SingleRight/BlankTail.lean) supplies the checked tail certificate. [Tail.lean](https://github.com/lcww1/turmite-lean/blob/56b2de7639d43bfc49d7fc929bc225a9afd0a76f/TurmiteLean/Highways/SingleRight/Tail.lean) gives the split (2,0,n−6) for every n ≥ 690. Substitution in the ordinary formula gives **D = 36n − 68**. For example D(690) = 24,772. The argument uses the verified entry and the finite template calculation below. This package does not claim a single end-to-end Lean theorem connecting those pieces.

## Evaluate D for any split

The three integers a,b,c describe the first half. The second half uses their complements relative to the upper limits in each construction. Take the maximum of all enabled expressions. Full inputs and calculated D values are in [ledger.csv](ledger.csv). The first 683 rows use the earlier recorded entrances. The rows themselves cannot establish blank entry.

### 21 rights per half

Use 0 ≤ (a,b,c) ≤ (n−2,n−4,n−6), component by component.

| Expression | When enabled |
|---|---|
| 40n − 68 − 8(b+c) | Always |
| 24n + 12 + 8(b+c) | Always |
| 36n + 12 − 4a + 8(b+c) | a = n−2 |
| 20n + 4 + 8(a+b) | 0 < c < n−6 |
| 48n − 60 + 4a − 8(b+c) | a = 0 |
| 28n − 4 − 8a + 8c | b < n−4 |
| 28n − 36 + 8a − 8c | b > 0 |
| 36n − 44 − 8(a+b) | 0 < c < n−6 |

The first two average 32n − 28. The minimum occurs, for example, at (1,⌊(n−5)/2⌋,⌊(n−4)/2⌋). The componentwise upper endpoints give the maximum. In the infinite blank family the sixth expression dominates.

### 29 rights per half

Use 0 ≤ (a,b,c) ≤ (n−5,n−4,n−2).

| Expression | When enabled |
|---|---|
| 52n − 72 − 8(a+b) | Always |
| 36n + 8(a+b) | Always |
| 48n − 56 − 8(b+c) | Always |
| 40n − 16 + 8a − 8c | b > 0 |
| 40n − 40 − 8a + 8c | b < n−4 |
| 32n − 8 + 8(b+c) | Always |

The first two average 44n − 36, but their difference is eight modulo sixteen. The maximum must be at least four above that average. The minimum is attained at (0,n−5,0), and all upper endpoints attain the maximum.

## Why only a few linear expressions matter

1. [Pattern.lean](https://github.com/lcww1/turmite-lean/blob/56b2de7639d43bfc49d7fc929bc225a9afd0a76f/TurmiteLean/Highways/SingleRight/Pattern.lean) and [SecondPattern.lean](https://github.com/lcww1/turmite-lean/blob/56b2de7639d43bfc49d7fc929bc225a9afd0a76f/TurmiteLean/Highways/SingleRight/SecondPattern.lean) give the numbers of L turns following each R. Starting with the first R, rotate the incoming heading to north and keep the literal colour phase. See [gap.py](gap.py). Orientation changes neither elapsed time nor site equality.
2. Four consecutive L moves visit a square and restore the pose. For a string of 4q+r left turns, corner j, numbered from zero, occurs q+[j<r] times, four moves apart. Its first clock and multiplicity are affine in n,a,b,c. The next right turn begins at a position and heading independent of q. Construct both halves this way.
3. Group departures by the full translation. In the chosen frame this means x+y and the parity of x. Sort in the direction that makes the translated copies chronological, with time within one period breaking ties. The formal memory theorem gives the lag between adjacent visits as the difference between their class keys. Interior repetitions in a square contribute only four. For a boundary, the last clock of the first group is its first clock plus four times its multiplicity minus four. A pair of groups is adjacent precisely when both are nonempty and every intervening count vanishes.
4. The [generator](linear.py) retains 240 and 310 possible boundaries. Each listed winner has a nonzero later rank modulo n whenever enabled. Every valid boundary, even ignoring the colour exclusion, is bounded above by the maximum of the enabled winners. Thus that maximum is exact. It also bounds consecutive returns to colour zero. The later-rank exclusions refer to residues 0,n,…,7n. A separate range query checks 0 ≤ rank < 8n on the emitted boundaries.

## Evidence and scope

The [solver package](proofs) contains the integer queries, coefficient tables and generated Lean statements. The 240 and 310 boundary comparisons were also generated as Lean arithmetic obligations in [Split21](proofs/Split21.lean) and [Split29](proofs/Split29.lean). Both modules passed kernel replay. Derivation of the candidates from the lattice walk remains an external calculation. Every Z3 query is a search for a counterexample and returned unsatisfiable. The extrema refer to all integer n ≥ 7. The [direct checker](ledger.py) also unfolds translated copies in ordinary lattice coordinates without using the compressed class order. It verifies turn compatibility and D in all 1,490 splits at n = 7…10, all 683 ledger rows and four larger examples. [formula.py](formula.py) gives a constant-number-of-operations evaluator once the split is known. None of these checks supplies a missing proof of the long transient from blank.

### Reproduction

In a fresh copy use Python 3.11+ with assertions enabled, Z3 and Lean 4.34.1. The ledger and the optional independent blank tapes accompany the single-right study. Use the path to its root as SINGLE.

~~~sh
python3 -B formula.py
python3 -B generate.py
python3 -B ledger.py "$SINGLE/tools/entrances.csv" "$SINGLE/evidence/paths"
cd proofs
export LEAN_PATH="$PWD"
for i in Split21 Split29
do
  lean -j1 -o "$i.olean" "$i.lean"
  leanchecker --verbose "$i"
done
~~~

