"""Recover opposite-heading entries independently of the ordinary launch code.
Require at least one following ordinary block. A reversed block in isolation
cannot be detected just by looking backwards from maximal ordinary runs.
"""

from broad import *
from bisect import bisect_left
import csv

D = [(0, 1), (1, 0), (0, -1), (-1, 0)]
S = "L" + turns(W)[1:]


def trace(h, word):
    x = y = 0
    p = []
    for q in word:
        p.append((x, y))
        h = (h + (1 if q == "R" else -1)) % 4
        dx, dy = D[h]
        x += dx
        y += dy
    return p, (x, y, h)


assert trace(2, S) == trace(0, turns(W))
assert trace(0, turns(W))[1] == (1, 1, 0)
assert trace(0, turns(W))[0].count((0, 0)) == 1
hist = {int(t): w for t, w in rows("history")}
assert set(hist) == {a[0] for a in A}
opp = defaultdict(list)
report = []
for s, x, y, h, n in A:
    w = hist[s][-42:]
    if turns(w) != S:
        continue
    a = x - D[h][0] - D[(h + 1) % 4][0]
    b = y - D[h][1] - D[(h + 1) % 4][1]
    opp[a, b, h].append((s - 42, n + 1))
    report.append([s - 42, a, b, h, w[0], n + 1])


def get(a):
    rows = opp[tuple(a[:3])]
    j = bisect_left(rows, (a[7],))
    return rows[j] if j < len(rows) else None


def describe(t):
    r = get(cases[t])
    m = cases[t][10]
    return (
        "absent"
        if not r
        else "longer"
        if r[1] > m
        else "equal"
        if r[1] == m
        else "shorter"
    )


print(
    "Reversed entries",
    len(report),
    Counter(i[4] for i in report),
    max(report, key=lambda i: i[5]),
)
for group in [exact, [t for t, a in cases.items() if a[4] == P and a[7] < 10**11]]:
    missed = [t for t in group if pop(t) == "wrong" and not follow(t)]
    print(
        "Missed ordinary launches",
        len(missed),
        sorted(Counter(map(describe, missed)).items()),
    )
    print(
        "Gains",
        sorted(
            Counter(describe(t) for t in missed if cases[t][5] < cases[t][10]).items()
        ),
    )
    print(
        "Empty port",
        sorted(
            Counter(
                describe(t) for t in group if pop(t) == "empty" and not follow(t)
            ).items()
        ),
    )
with open("reversed.csv", "w") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(
        ["start", "x", "y", "ordinary_heading", "old", "length_including_reversed"]
    )
    w.writerows(report)
with open("competition.csv") as f:
    header, *cohort = list(csv.reader(f))
with open("competition.csv", "w") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(header + ["reversed_start", "reversed_length"])
    for row in cohort:
        t = int(row[0])
        r = get(cases[t]) if not follow(t) else None
        w.writerow(row + list(r or ("", "")))
print(
    "Reversed gains by site",
    sorted(
        Counter(
            (cases[t][8], describe(t))
            for t in exact
            if cases[t][5] < cases[t][10] and not follow(t)
        ).items()
    ),
)
