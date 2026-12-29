"""First-read histories of all exact 92-move approaches with positive supply."""

from table import *
import csv


def projected(n, axis):
    # Apply a half-turn to obtain sweeps in the other direction.
    sign = 1 if axis[1] == "+" else -1
    horizontal = axis[0] == "U"
    stages = range(-4, n + 1) if horizontal else range(-1, n + 6)
    for j in stages if sign > 0 else reversed(stages):
        for _, k, h, c in unit(U if horizontal else V, 0):
            if sign < 0:
                k, h = 8 - k, (h + 2) % 4
            height = j + sign * (1 - c)
            i = height - (min(0, 5 - k) if horizontal else min(5, k))
            if 0 <= i < n and 0 <= k < 9:
                yield i, k, h, c


def compare(t, trace):
    n = cases[t][5]
    for axis in ("U+", "U-", "V+", "V-"):
        expected = list(projected(n, axis))
        assert len(expected) == 18 * n
        if trace == expected:
            return axis, "full"
        if len(trace) == 18 * n - 1 and (n - 1, 5, 3, 1) in expected:
            short = expected.copy()
            short.remove((n - 1, 5, 3, 1))
            if trace == short:
                return axis, "short"
        filt = [a for a in trace if a[3] < 2]
        if filt == expected:
            assert all(k == 8 and (h, c) == (0, 2) for i, k, h, c in trace if c >= 2)
            return axis, "extra"
        if t == 91829073779 and axis == "U+":
            assert n == 12
            assert expected[147:150] == [(11, 8, 0, 0), (10, 7, 3, 0), (10, 8, 2, 1)]
            expected[147:150] = [
                (10, 8, 0, 1),
                (11, 8, 0, 0),
                (10, 7, 3, 0),
                (10, 8, 2, 2),
            ]
            assert expected == trace
            return axis, "detour"
    raise AssertionError(t)


def main():
    old = F + "3551000246" + "522542225422352666306331054203331443142"
    selected = {int(t) - 92 for t, w in rows("history") if w == old}
    D = defaultdict(list)
    prior = Counter()
    for line in open("directlog"):
        t, d, i, k, h, c = map(int, line.split())
        assert t in selected and prior[t] < d < t
        prior[t] = d
        D[t].append((i, k, h, c))
    assert selected == set(D) and len(D) == 526
    totals = Counter()
    heads = {}
    for line in open("ledger"):
        if line.startswith("H "):
            _, t, d, i, k, h, c = line.split()
            t, i, k = int(t), int(i), int(k)
            if 0 <= i < cases[t][5] and 0 <= k < 9:
                heads.setdefault(t, []).append((i, k, int(h), int(c)))
    assert len(heads) == 7 and all(D[t] == A for t, A in heads.items())
    with open("origins.csv", "w") as f:
        out = csv.writer(f, lineterminator="\n")
        out.writerow(["start", "length", "axis", "kind", "departures"])
        for t in sorted(selected):
            a = cases[t]
            n = a[5]
            assert a[7:11] == [t + 53, 2, 1, n]
            g = [0] * (n * 9)
            for i, k, h, c in D[t]:
                assert g[9 * i + k] == c
                g[9 * i + k] = (c + 1) % 7
            s = "".join(map(str, g))
            assert all(keep(s[j : j + 9]) for j in range(0, 9 * n - 9, 9)) and last(
                s[-9:]
            )
            axis, kind = compare(t, D[t])
            totals[axis, kind] += 1
            out.writerow([t, n, axis, kind, len(D[t])])
    print("Direct histories", sum(map(len, D.values())), sorted(totals.items()))
    print(
        "Long direct histories",
        [(t, cases[t][5], *compare(t, D[t])) for t in sorted(heads)],
    )


if __name__ == "__main__":
    main()
