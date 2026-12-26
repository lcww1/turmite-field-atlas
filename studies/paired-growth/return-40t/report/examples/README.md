# Two ways back to home

Liam Welsh (lcww1) · RLLLLRRRRR · 26 December 2026

Start with the six Python examples below. They use the standard library with Python 3.10 or later. Run each beside its data files. The two Lean modules are standalone and were checked with Lean 4.35.0. No network access is required.

| Example | What it checks |
|---|---|
| python3 return40.py | Seven short connections, the first surviving connection, 128 switch settings, and the following physical visits |
| python3 contrast40.py | A second 332-move approach at column 38 and the 25 settings where the earlier rule gives a different answer |
| python3 exchange40.py | The twelve-move trip, 857 retained poses, detached arc of length eleven and physical 868-move route |
| python3 growth40.py | The paired 4, 8, 20, 32 growth cases, one snapshot per change |
| python3 nextvisit40.py | The approach trip and physical visit after each recorded growth sequence |
| python3 strip40.py | The two eastern excursions and the restricted two-entry test at (46,11) |

Clocks are counts of completed moves before a read. The ant starts at the origin heading north on a blank square lattice. North, east, south and west have codes 0 through 3. Each read uses the current digit, turns right on 0 and 5 through 9 or left on 1 through 4, advances the digit modulo ten and moves one cell. Home is (0,0,N).

The first comparison tracks (43,1,S) and (43,−2,E). At clock 39,014,883,416,162 a change at (37,1) restored a connection that survived the return home. The target reads were at 39,014,883,416,478 and 39,014,883,416,517. The two six-switch tests preserve the approach but alter the turns available after it. Their fractions describe a finite test set. Reachability of the edited inputs from blank is not asserted.

At 39,117,280,675,316 a twelve-move circuit handed an 868-pose circuit to home. Under the observed order of four arcs, preserving the long length requires that the detached arc contain eleven poses. The analogous condition for the earlier four-move case is three. In the full interval, 604,531 transfers in the measured twelve-move family preserved length. Only one had length 868. It included both targets.

The growth examples are indexed from eight separate trillion-move intervals. Only upper circuits entirely outside the radius-27 cut and their reflections are followed. Distinct upper anchors can describe one growing square. The small examples verify the recorded trips. Checking intervening absences and census totals requires the original full ledgers. The gate example supplies arrival poses on copied fields. It cannot determine waiting times.

The physical walk was still on side 152 after 40 trillion moves. This leaves the predicted 570 moves from side 153 to 154 untested on a natural arrival.

Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch). The [39-trillion study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/traffic-39t/) describes the seven earlier joins.


## Earlier studies

### Three earlier counts decide 103 alternatives

Liam Welsh (lcww1) · RLLLLRRRRR · 26 December 2026

This extends the [38-trillion study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/gate-38t/). The question is whether an eight-cell change to a measured count field at 34 trillion moves could survive the checks used there. Tim McNamara’s [turmite-autoresearch](https://github.com/timClicks/turmite-autoresearch) supplied the slow-grower census and the motivation for this investigation.

## Start with the absolute traffic test

Run `python3 early39.py` with Python 3.10 or later. The examples need only the standard library. Clocks count completed moves before a read. The origin is (0,0), north is positive y, headings 0 to 3 are N, E, S, W. The first departure reads 0 and turns right.

At a return home, total departures determine how many times each incoming heading was followed by each turn. The script derives the numbers independently from the north and east, then checks them against the west and south reconstruction. Every transition used in a measured earlier prefix must fit inside the total claimed by a proposed later ledger. The 103 edits are fixed before this check.

| Source | Arrival | Turn | Already used | Edits ruled out |
|---|---|---|---:|---:|
| (−42, −2) | N | right | 1 | 100 |
| (−37, 0) | W | left | 2 | 4 |
| (47, −12) | W | left | 1 | 2 |

Overlaps leave 103 distinct exclusions. Each site has the same visit count under every edit. Changing counts elsewhere changes the allowed directional traffic here. Edits 1, 10 and 11 have disjoint sets of individual violating transition counts at the two-trillion prefix. This proves that three such comparisons are necessary even when edited sites are allowed. It also applies at earlier times by monotonicity.

The first and third rows already exclude every edit except 10 at home 1,229,999,999,988. At the start of the decisive trip, 1,232,797,593,700, every directional total still fits edit 10. The second west-to-south turn at (−37,0) reads 4 at clock **1,232,797,594,213**, offset 513. Its update gives the first complete exclusion at **1,232,797,594,214**. The supplied short trip and earlier snapshots suffice to check the claim. The full study also replays the 10,000,000,004 moves between the two bracketing homes.

The four supporting departures have pre-read clocks 7,989,449 at (47,−12), 460,487,117,516 at (−42,−2), and 1,232,797,593,109 and 1,232,797,594,213 at (−37,0). The two west-to-south turns are 1,104 moves apart.

These comparisons use an earlier measured prefix of the same walk. They do not test reachability from the 34-trillion field alone. The conclusion is limited to these 103 alternatives.

## Two other checks

- `python3 history39.py` checks the seven evidence windows, then follows the changed past of edit 9 until its budget goes negative at (−43,−1). It uses the recorded order of boundary crossings. The clocks on the changed path may drift. The historical questions compare turns at fixed visit ordinals, a different unit of evidence from a cumulative direction count.
- `python3 swap39.py` checks three fresh transfers of a circuit of length 388. A four-step trip changes two turns. The following circuit has the same length as the old large one and retains 385 of its poses. The last sample repeats the four reads 8,0,0,8 at 38,000,243,087,956. No claim of recurrence of the whole board follows.

The four snapshots in `python3 thread39.py` show how two four-cycles at (43,1) and (43,−2) grow to lengths 8, 20 and 32. The circuits reconnect to home for 29 states in seven brief intervals without either site being read again. The full study checks the long gaps between the four trips.

The [previous experiments](study38.md) give the original gate result and earlier checks. All snapshots and boundary streams are supplied inputs. No script here needs to replay trillions of moves.
