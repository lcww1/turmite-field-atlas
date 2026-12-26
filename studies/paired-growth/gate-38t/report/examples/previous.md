# How much can the path hide?

Liam Welsh (lcww1) · 25 December 2026 · RLLLLRRRRR

Open previous.html to explore the 64 combinations offline. Use Python 3.10 or newer. No packages or network connection are needed. In this directory run

```sh
python3 -B check.py
python3 -B check.py --all
```

The first command replays three historical trips for all 25 gate choices. It checks the count of path-preserving assignments and the two-gate connection test, finds the two-cell bypass and recomputes the minimum sets of fixed turns. The second also tests simultaneous switches for all circuit pairs with contacts in the measured rectangle. It tests every nonempty subset through eight contacts and a fixed sample thereafter. A failure raises an exception.

## Quick example

At 34 trillion moves the two cells (45, 1) and (45, −2) both contain 9. Through 35 trillion each gives two R turns. Starting either cell at 7 also gives RR. The first different read is immediate on first contact, but the first possible different turn is on the third departure from the edited site. Clocks label poses before they read.

| Upper start | Lower start | Final gate turns | C and W at the third recorded return |
|---|---|---|---|
| 9 | 9 | LL | Separate, lengths 12 and 844 |
| 7 | 9 | RL | Together, length 856 |
| 9 | 7 | LR | Together, length 856 |
| 7 | 7 | RR | Separate, lengths 28 and 828 |

C = (44, 0, S) and W = (−45, 46, W). The nine and seven cases represent all 25 choices from 5 through 9. Keeping other sites as recorded gives the displayed lengths. The connection test survives all other visited-site edits preserving that same itinerary. An edited start need not be reachable from the blank board.

## Inspect the data

The small pack includes three home boards in tile35.json. Each hex pair encodes one digit. The counts34.gz, counts35.gz and counts36.gz files contain cumulative departure counts, 20,064 unsigned little-endian 64-bit integers each. Row-major index is x + 55 + 132(y + 76). Digits are counts modulo 10. N, E, S, W have values 0, 1, 2, 3. A blank exterior is used for the measured boards.

In the following example, 251 denotes a minimum number of untouched turns to fix given the earlier path. Every omitted pin has a counterexample, expressed as flat cell indices to switch and a two-letter gate setting. A separate lower-bound calculation applies to any choice of pins.

```sh
python3 -B - <<'PY'
import check
cert = check.certificates()['same_path']
print(cert['minimum'], cert['parts'])
print([check.loc(k) for k in cert['pins']])
print(cert['one_omitted'][0])
PY
```

Read theorem.md for the arguments and their limits. The full study checks the supplied boards against the physical records. This standalone example takes the snapshots as inputs and does not simulate trillions of moves. Tim McNamara's slow-grower census supplied the research lead.

## The western trip

The file west36.json contains the 348-move trip's home field and the four opening/closing clock pairs. The default test replays the gate controls and 64 combinations of eight site edits. They give 46 different histories of home membership. See windows.md for the distinction between the gate prediction and the subsequent search. The full report includes the more detailed decision procedure and both interval checks.
