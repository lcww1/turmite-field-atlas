#!/usr/bin/env python3
"""Standalone certificate checker. Needs only graph.json and Python 3.10+.
See Proof.md for the connection between these finite conditions and the walks."""

import csv, json, sys
from collections import Counter, defaultdict
from pathlib import Path

S = "LLRLRRLLL"
X = (0, 1, 0, -1)
LOW = ((0, 2, 1), (0, 2, 1), (1, 2, 1))


def check(path):
    assert __debug__
    nodes, edges = json.loads(Path(path).read_text())
    assert nodes[0] is None and len(nodes) == 529 and len(edges) == 877
    cross = [()] + [tuple(map(tuple, v)) for v in nodes[1:]]
    assert len(cross) == len(set(cross))
    for sig in cross[1:]:
        assert sig and sig[0][0] == 0 and len(sig) % 2 == 0
        for i, (x, g) in enumerate(sig):
            assert type(x) == type(g) == int and g in range(4) and g // 2 == i % 2

    succ = defaultdict(list)
    roots = set()
    for a, b, delta, rows in edges:
        assert (
            type(a) == type(b) == type(delta) == int
            and 0 <= a < len(nodes)
            and (b == -1 or 0 < b < len(nodes))
        )
        r = tuple(map(tuple, rows))
        assert r and (a, r) not in roots
        roots.add((a, r))
        if a == 0:
            assert r == LOW
        else:
            assert r[0][1] < 2 and r[-1][2] >= 2
        below, above = [], []
        trace = [[], []]
        for j, (x, h, g) in enumerate(r):
            assert type(x) == type(h) == type(g) == int
            assert h in range(4) and g in range(4) and (g - h) % 2
            if j:
                assert (h < 2) == (r[j - 1][2] >= 2)
            # An arrival is registered at the x of the previous departure.
            if a or j:
                (below if h < 2 else above).append((x - X[h], h))
            (above if g < 2 else below).append((x, g))
            trace[x % 2].append((x, j, "LR"[(g - h) % 4 == 1]))
        if not a:
            # The final return to the bottom is the next period's first arrival.
            above.append((-2 - X[2], 2))
        assert tuple(below) == cross[a]
        if b == -1:
            assert not above and delta == 0
        else:
            assert tuple((x - delta, g) for x, g in above) == cross[b]
        for lane in trace:
            assert S.startswith("".join(v for _, _, v in sorted(lane)))
        succ[a].append((b, len(r)))

    # Count from the terminal back. Nonempty sets must drain, excluding cycles.
    known = {-1: Counter({0: 1})}
    todo = set(range(len(nodes)))
    while todo:
        ready = {i for i in todo if succ[i] and all(j in known for j, d in succ[i])}
        assert ready, "dead end or cycle"
        for i in ready:
            p = Counter()
            for j, d in succ[i]:
                for t, m in known[j].items():
                    p[t + d] += m
            known[i] = p
        todo -= ready
    reach = {0}
    stack = [0]
    while stack:
        for j, n in succ[stack.pop()]:
            if j not in reach:
                reach.add(j)
                stack.append(j)
    assert set(known) == reach and len(succ[0]) == 1
    return known[0]


if __name__ == "__main__":
    result = check(sys.argv[1] if len(sys.argv) > 1 else "graph.json")
    print(
        "Interfaces 528, rows 877. Total",
        sum(result.values()),
        "periods",
        len(result),
        "range",
        min(result),
        max(result),
    )
    print("Most frequent", result.most_common(5))
    print(
        "One period per order, total departures", sum(p * v for p, v in result.items())
    )
    if len(sys.argv) > 2:
        with open(sys.argv[2], "w") as f:
            wr = csv.writer(f, lineterminator="\n")
            wr.writerow(["least_period", "orders"])
            wr.writerows(sorted(result.items()))
