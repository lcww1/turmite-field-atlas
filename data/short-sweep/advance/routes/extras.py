"""Retrospective expansions of the graph after the length-19 test.

The frozen score never includes any match obtained from this file.
"""

from link import *
from forty import W1, W2, P15, sample, Switch

W480 = "LLRLRRLLLRLLLLLLLLR"
W484 = "LLRLRRLLLRLLLRRLLRR"
W532 = "LLRLRRLLLRLLLLLRRLR"
W376 = "LLRLRRLLLRLLLLLRLRR"
W1584 = "LLRLRRLLLRLLLLRRLRL"
primary = [W480, W484]
secondary = [W1, W2, W376, W532, W1584]


def attach(table, rows, thresholds, ids, word):
    assert len(rows) == len(thresholds) == len(ids) - 2
    for j, (r, t) in enumerate(zip(rows, thresholds)):
        table[ids[j + 1]] = split_top(r, t)
    result = []
    for i, j in pairwise(ids):
        (row,) = movable(table, i, j, word)
        check_edge(row, table, word)
        result.append(row)
    return result


def extended(word):
    table, edges = reconnect()
    key = (word * 19)[:19]
    if key.startswith(A[:15]):
        # The primary 484 observation has a different 15th decision.
        edges = [
            e
            for e in edges
            if e[0] not in (519, 520, 521, 907, 908, 909)
            and e[1] not in (907, 640)
            and e[0] < 640
        ]
        a = sample(W484)
        edges += attach(table, a[14:16], [11, 11], [519, 957, 958, 522], A[:15])
        edges += cap(table, 523, 1, 13, a[-9:], 960)
        if key.startswith(A):
            edges += cap(
                table,
                9,
                8,
                14,
                next(frames(read(ROOT / "inputs" / "LLRLRRLLLRLLLRRLLR.proof")[1]))[1][
                    19:
                ],
                600,
            )
    elif key.startswith(P15):
        a = sample(W480)
        edges += attach(
            table, a[13:20], [8, 8, 7, 7, 7, 7, 7], [76, *range(900, 907), 522], P15
        )
        if key.startswith(B):
            edges += cap(
                table,
                32,
                10,
                17,
                next(frames(read(ROOT / "inputs" / "LLRLRRLLLRLLLLLLRL.proof")[1]))[1][
                    25:
                ],
                620,
            )
        if key.startswith(W532[:18]):
            # Either the familiar or the alternative nine-row ending, both 104 moves.
            a = sample(W532)
            assert a[-9:] == [
                [(x - 4, h, g) for x, h, g in r] for r in sample(W484)[-9:]
            ]
            edges += cap(table, 523, 1, 9, a[-9:], 960)
            # Fixed connector to the repeatable pair, then another to the shared gate.
            # The split between rows 13 and 14 is a return to the row-11 port.
            for label0, start, end in ((980, 4, 11), (990, 11, 13), (1000, 13, 19)):
                start0 = 4 if start == 4 else 940
                z = 1 if start == 4 else 0
                x = 1 if start == 4 else 0
                target = 522 if end == 19 else 940
                high = 3 if end == 19 else 0
                finalx = 6 if end == 19 else 0
                blocks = cap(table, start0, z, x, a[start:end], label0)
                if target == 940:
                    from forty import pins, upper

                    table[940] = pins(upper(a[end - 1]))
                u, v, b, c, dx, m, row = blocks[-1]
                blocks[-1] = (u, target, b, high, finalx - x, m, row)
                edges += blocks
        if key == W376:
            edges += cap(table, 37, 2, 6, sample(W376)[8:], 1040)
    else:
        raise ValueError("No additional entrance for this word")
    for e in edges:
        check_edge(e, table, key)
    labels = defaultdict(list)
    for u, v, a, b, s, m, r in edges:
        q = u, signs(r)
        for z, mv in labels[q]:
            assert (not m and a < z) or (not mv and z < a), (u, v, a, z, signs(r))
        labels[q].append((a, m))
    return table, edges


class Extra(Routes):
    def __init__(self, word):
        _, self.edges = extended(word)
        self.adj = defaultdict(list)
        self.name = "extra"
        for i, e in enumerate(self.edges):
            self.adj[e[0]].append(i)


def extra_compare(w):
    rule, t, r = read(ROOT / "tests" / (w + ".proof"))
    assert rule == w
    g = Switch() if w in (W1, W2) else Extra(w)
    hit = compare(g, rule, t, r)
    assert hit, rule
    cut, rank, _, se = hit
    return cut, rank, g.ways(len(t)), se


if __name__ == "__main__":
    for w in primary + secondary[:-1]:
        c, i, n, s = extra_compare(w)
        print(w, s["period"], c, i, n)
