# Proof guide for RLLLLRRRRR

Liam Welsh (lcww1) · December 2026. This study follows Tim McNamara’s slow-grower census.

From the directory containing `report`, with Lean 4.35.0 and its `leanchecker` on PATH, use a fresh writable working directory and run

```sh
sh report/lean/check.sh
```

The script compiles 83 modules with warnings promoted to errors, then checks the modules with `leanchecker`. The [log](../data/proof.log) records the version and axiom checks. The twelve-trip theorem, the two-row results, the geometric reductions and the local circuit proofs use no native decision axiom. The two height-three entry bounds depend on four explicit native computation axioms in ThirdCheck. The log lists them. No Mathlib or external solver is required.

## Height three and the thirteenth contact

[ThirdEntry](ThirdEntry.lean) proves `trip21` and `trip23` for the real transition rule from a reachable home, conditional on a specified contact history. [ThirdHistory](ThirdHistory.lean) contains the reduction and [ThirdSides](ThirdSides.lean) gives the crossing rules. All board writes are retained.

Trips 1–6 each have exactly one upper excursion into y ≥ 3 at x = −1. Trips 7–12 each have one at x = +1. The first five land at x = −2 on y = 2. A sixth landing at −2 gives the trip-21 result. A sixth landing anywhere at x ≤ −4 gives the trip-23 result. Landings 7 through 12 may be anywhere at x ≤ −4. Every completed trip after twelve before the proposed entry must miss the strip. Earlier gaps or extra passages change the problem. Since k counts completed trips, the proposed entry has index k + 1.

The result also excludes reaching x ≥ 3 with 0 ≤ y < 3 on the approach to the first new contact before the bound. At minimum there are eight or ten silent trips. The constructive examples at 21 and 23 use finite edited boards. Their reachability from blank remains unknown.

### Why two overlapping windows suffice

For a counterexample, the first twelve trips are long, so both age and remaining budget are tight after every return through twelve. The start masks in [Third](Third.lean) use the two coordinate projections of those tight pairs. [ThirdLogic](ThirdLogic.lean) and [ThirdMoves](ThirdMoves.lean) track possible digits, repeated poses and the even digit on any second read. They justify pruning. No branch can succeed by exhausting search fuel.

Partition the initial digit at (1,1). For 1 or 9, follow x = −3 to 1 on rows 0 through 2. For every other digit use x = −2 to 2. A route leaving either side may return by any legal lane or finish its upper half outside. The western detours may include landings left of the window. On later trips a right exit alone is already counted as a possible counterexample. [ThirdFar](ThirdFar.lean) proves coverage for arbitrary-length excursions. The independent C++ search from the previous interval uses a different nested projection.

[ThirdCheck](ThirdCheck.lean) runs the four finite checks with Lean's `native_decide`. [ThirdHistory](ThirdHistory.lean) proves `reduction` independently of these axioms. Kernel rechecking a dependent theorem leaves the native computation assumptions visible.

## Candidate circuits

[Barrier](Barrier.lean) proves exclusion for the two incoming-pose lists on any trip starting with the prescribed turns. [Closure](Closure.lean) checks their common translated five-move pattern. This includes the change on the second read of the starting site. [CentrePrefix](CentrePrefix.lean) isolates the nine reads through a possible centre visit. [ThreePorts](ThreePorts.lean) proves the 11, 10 and 13 step distances to the centre given the specified departure turns and real entry. These statements imply no date for such an entry.

[CentreTurns](CentreTurns.lean) is a retrospective extension. Allow any right-turn digit at (43,3) and (42,1) in the specified 13-read approach. Lean checks all 13 incoming poses and the exit while keeping the two digits as parameters. The forecast uses 8 and 6. The natural visit used 9 and 0. The generalisation was made after seeing those two discrepancies.

## The two-cell theorem

The rule and reachable-state definitions are in [West](West.lean) and [Paint](Paint.lean). A [Trip](Excursion.lean) records all departures in reverse chronological order since the home pose (0,0,N). It forbids another step from home after a nonempty path. At a reachable home, the frozen route agrees with the physical route until the next return. A pose cannot repeat. Each site admits two legal incoming headings. If both occur, the first digit must be odd by the linked labels of the two headings. [Axis](Axis.lean) supplies the reflection of the home board.

Write h for the home digit and e for its east neighbour. During a completed trip let i and j count the writes at those two sites. [PairMoves](PairMoves.lean) proves the following necessary conditions directly from the walk.

* Home is used once or twice. East is used at most twice. A double use requires an odd starting digit.
* If h turns right, the next read is at east, hence j ≥ 1.
* If h turns left, the only way to enter east heading east is a second visit to home, heading south. There can also be one westbound visit. Thus j ≤ i.
* The new digits are h + i and e + j modulo 10.

Two right turns force a return in exactly four moves by reflection. For all other pairs, [PairBounds](PairBounds.lean) checks two integer labels on all 100 pairs. The forward allowance decreases strictly on every allowed transition, the elapsed allowance increases strictly and their sum is at most 12. A four-move left square may also be counted by this relaxation.

[TwoCells](TwoCells.lean) proves `PairBounds.limit` and `PairBounds.afterTwelve`. A run of successive complete first returns longer than four moves has length at most 12. After twelve, the pair is one of 55, 56, 57, 58, 59, 65, 75. Two consecutive right squares are forced, with the complete four-step pose list given for each. None of these statements assumes a particular strip, clock, side length, or completion of all future trips.

[PairRate](PairRate.lean) also bounds the number L of trips longer than four among n complete trips. With initial and final credits C and C′, it proves 6L + C′ ≤ 5n + C, where C ≤ 12. Consequently at least (n − C)/6 trips must have length at most four. The inequality is conservative. The graph permits transitions that need not occur physically.

## What happens after six contacts at height two

[Window](Window.lean) considers eight cells in columns −2…1 and rows 0…1. It carries sets of possible digits, updates them after each turn and excludes repeated incoming poses. A counterexample or exhausted fuel rejects the certificate. [WindowLogic](WindowLogic.lean) relates each abstract read to the concrete digit. [Detours](Detours.lean) proves the reduction including arbitrary side excursions and the prohibition on returning from below the axis before home.

[Seventh](Seventh.lean) proves `Window.seventh` for six **consecutive** completed first returns, each entering y ≥ 2 once at (0,2,N) and returning at (−1,1,S). The next home digit is 1, 3 or 4. The first entrance on trip seven, if any, has x ≤ −2. The premises use physical steps throughout. No abstract-search assumption remains.

[Spacing](Spacing.lean), [SpacingLogic](SpacingLogic.lean), [GapDetours](GapDetours.lean) and [GapPlacement](GapPlacement.lean) cover a different experiment. Insert exactly one nonempty silent trip after g of the six contacts, with 1 ≤ g ≤ 6. If the next trip first enters at (+2,2,N), then **g = 3 or g = 6**. The theorem is necessary only. A positive example on an edited field does not prove a walk from blank can attain either slot.

## The first change of a protected circuit

[PhysicalRank](PhysicalRank.lean) bounds progress using nonnegative integer labels on incoming poses. [Charged](Charged.lean) discounts each trip forced into the right square. This is valid when the labels on the opposite headings at home and east are zero. Only those upper cells are written on a compulsory right square. The payment inequality proved in PairRate converts the resulting spatial cost to a bound on the number of completed physical trips.

[Saved21](Saved21.lean) verifies that the protected family is closed, that the side of the axis and allowed approach restrictions hold and that the candidate digits initially turn right. [ChargeCheck](ChargeCheck.lean) verifies the slope and floor conditions. [Weight21](Weight21.lean) proves `Weight21.saved`. For any reachable home satisfying the packed digit premises, a first change of this family must read **0** after at least **30** completed trips. A change before 32 can only be at (−41,1,N). The arithmetic uses 26 units of spatial cost and a starting credit of 9, so 6 × 26 ≤ 5n + 9. For the other approaches the cost is at least 28.

The tables were built from the home four steps before 21 trillion moves. The proofs check the tables and implications for any board satisfying their premises. Reaching this particular board, the observed clocks, the per-approach dynamic calculation and the three-row search in `slots.cpp` are computational checks outside Lean. Earlier modules such as Saved20 and Weight20 concern different starting boards.
