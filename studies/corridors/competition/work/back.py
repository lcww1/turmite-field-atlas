"""Find the first violation of contact capacity before the opposite launch."""

from broad import *
import csv

trials = {}
for row in csv.DictReader(open("competition.csv")):
    if row["outcome"] == "gain" and row["reversed_start"]:
        t = int(row["start"])
        x, y, h, w, p, n, b, r, z, j, m, l = cases[t]
        s = int(row["reversed_start"])
        assert r - 43 not in trials and n < m
        trials[r - 43] = (t, x, y, h, s, z, j, m)
assert len(trials) == 18
if "--plan" in sys.argv:
    jobs = set()
    with open("postplan", "w") as out:
        for label, (t, x, y, h, s, z, j, m) in trials.items():
            print(label, x, y, h, s, z, j, m, 0, 1, 0, 0, file=out)
            jobs.update(
                range(
                    (label + 43) // (2 * 10**9) * 2, (s - 1) // (2 * 10**9) * 2 + 1, 2
                )
            )
    print(*sorted(jobs))
else:
    first = {}
    for l in open("before"):
        label, d, i, k, h, c, b, e = map(int, l.split())
        t, x, y, H, s, z, j, m = trials[label]
        assert label + 43 <= d < s and 0 <= i < m and k in range(9)
        if b:
            first.setdefault(t, (d, i, k, h, c))
    assert len(first) == 18
    rows = []
    for label, (t, x, y, h, s, z, j, m) in trials.items():
        d, i, k, di, c = first[t]
        rows.append([t, label + 43, m, s, d, i, k, di, c, s - d])
    print(
        "First damage before opposite entry",
        sorted(Counter((i, k, h, c) for d, i, k, h, c in first.values()).items()),
    )
    with open("before.csv", "w") as f:
        out = csv.writer(f, lineterminator="\n")
        out.writerow(
            "preparation contact capacity opposite_start damage layer lane heading old gap".split()
        )
        out.writerows(sorted(rows))
