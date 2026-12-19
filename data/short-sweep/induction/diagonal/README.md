# Diagonal translations and an obstruction to one-sided induction

[Unit displacement proof](UNIT.md) · [Cut enumeration](CHRONOLOGY.md) · [Repeatable band](BAND.md)

**LRL cannot enter a translating tail of displacement (±1,±1), at any width, period or onset.** This applies to every finite seed. The same proof covers LRLL and both literal doubles LRLLRL and LRLLLRLL. It uses the order of visits at just three extreme levels. The last southbound departure at one site would be followed four moves later by its first westbound arrival. These require two successive Rs there, which the rule forbids.

For larger diagonal displacements the order constraints force substantial transverse motion. Let d be the absolute value of each displacement component. Take the diagonal coordinate perpendicular to the displacement. A transverse cut separates two consecutive values of that coordinate. Over one period every cut has equal crossing counts in the two directions.

| LRL displacement magnitude d | Necessary crossings **each way** on some cut per period |
|---:|---:|
| 1 | Impossible |
| 2 | ≥ 13 |
| 3 | ≥ 12 |
| 4 | ≥ 11 |
| 5 | ≥ 9 |

The lower bounds come from exhaustive checks of necessary local histories at the edge of a proposed strip. They apply at every width and carry over to every exact power. The thresholds are tested bounds. They need not be optimal.

## What prevents a simple induction?

A [repeatable family of LRL bands](BAND.md) with 9 + 4k levels has at most 12 crossings each way across every level boundary per translate by (2,2). It obeys the turns and timing inside the band for every k ≥ 0. A finite painted tape suffices if one is free to prescribe the entries through the open side. Thus increasing depth alone need not increase the number of such entries. The clock of an actual walk outside the band remains a substantive constraint. Indeed the d = 2 exclusion uses the opposite edge of a complete translating strip.

Within one uninterrupted excursion in this family, a colour-1 read has age 28 + 64(k−1) for k ≥ 1 and its intervening path reaches displacement (5,1−4k) from the read site. Thus even a fixed cut count allows arbitrarily large memory radii across these prepared starts.

This family leaves open whether the entries can arise from blank by the ordinary walk. It supplies no escaping finite seed for the unconstrained plane. The results do not establish unbounded ages, a return theorem, or exclusion of all diagonal translations.

## Reproduce

With Python 3.10+ and a C++17 compiler, run from this directory.

```sh
python3 -B band.py
sh replay.sh
```

The first command verifies the finite extension certificate and directly simulates selected instances. The second rebuilds [layers.csv](layers.csv) with [chronology.cpp](chronology.cpp) and compares both receipts. The enumeration uses exact local visit lists. Its storage guards abort the run on exhaustion. The unit proof is mathematical and the larger-displacement checks use external code. These results have no Lean kernel certificate here.
