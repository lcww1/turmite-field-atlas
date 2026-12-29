"""Reapply the capacity test from the first contact up to the ordinary pose.
The boundary scanner activates at field one plus 43. Use r-43 as a label.
"""

from broad import *
from bisect import bisect_right
import csv

home = {int(t): int(s) for a, t, s, *_ in map(str.split, open("contacts")) if a == "L"}
sample = {}
for t in sorted(exact):
    x, y, h, _, _, n, b, r, z, j, m, l = cases[t]
    if z == 12 and m > n:
        assert r - 43 not in sample
        sample[r - 43] = (
            t,
            x,
            y,
            h,
            r,
            z,
            j,
            m,
            min(home.get(t, 10**11), r + 2 * 10**9),
        )
assert len(sample) == 25


def plan():
    jobs = set()
    with open("postplan", "w") as out:
        for label, (t, x, y, h, r, z, j, m, end) in sample.items():
            print(label, x, y, h, end, z, j, m, 0, 1, 0, 0, file=out)
            jobs.update(
                range(r // (2 * 10**9) * 2, (end - 1) // (2 * 10**9) * 2 + 1, 2)
            )
    print(*sorted(jobs))


def report():
    clocks = [a[0] for a in A]
    parallel = {
        int(d["preparation"]): int(d["parallel_start"]) + 42 * int(d["parallel_length"])
        for d in csv.DictReader(open("parallel.csv"))
    }
    first = {}
    for line in open("later"):
        label, d, i, k, h, c, b, e = map(int, line.split())
        t, x, y, H, r, z, j, m, end = sample[label]
        assert r <= d < end and 0 <= i < m and 0 <= k < 9
        if not b or t in first:
            continue
        w = bisect_right(clocks, d) - 1
        s, X, Y, L, N = A[w]
        f = (d - s) % 42 if s <= d < s + 42 * N else ""
        if t in parallel:
            assert d >= parallel[t]
        first[t] = [d, i, k, h, c, f]
    with open("site12.csv", "w") as f:
        out = csv.writer(f, lineterminator="\n")
        out.writerow(
            "preparation contact capacity stop ordinary_pose parallel_end damage layer lane heading old phase".split()
        )
        for t, x, y, h, r, z, j, m, end in sample.values():
            out.writerow(
                [
                    t,
                    r,
                    m,
                    end,
                    home.get(t, ""),
                    parallel.get(t, ""),
                    *first.get(t, [""] * 6),
                ]
            )
    print(
        "Site 12 first damage",
        len(first),
        sorted(Counter((v[2], v[3], v[4]) for v in first.values()).items()),
    )


if __name__ == "__main__":
    if "--plan" in sys.argv:
        plan()
    else:
        report()
