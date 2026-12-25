"""Directly assign every Boolean variable of the 19-trip control from a physical replay.
No optimizing solver is used. Check the original and column-balanced completions.
"""

from right import *
from lift import *
from columns import bad
import csv
from pairs import pair, EDGES
from functools import lru_cache


def alignment(d, p):
    x, y, h = p
    total = (
        sum(d[ix(x, j)] for j in range(y + (h == 2), 76))
        if h % 2 == 0
        else sum(d[ix(j, y)] for j in range(x + (h == 3), 77))
    )
    return (x + int(h in (1, 2)) + total) % 2


def replay(g, change):
    if not change:
        return load(g, 19)
    d = bytearray(20064)
    for x, y, c in json.loads((P / f"column-{g}-19.json").read_text()):
        require(0 < c < 10 and y >= 0 and d[ix(x, y)] == 0)
        d[ix(x, y)] = d[ix(x, -1 - y)] = c
    return d


def verify(g, k, change, labels, clauses):
    f = replay(k, change)
    require(not any(faults(f)))
    defects = bad(f)
    require(bool(defects) != bool(change))
    _, strip = supplied(g, 13)
    before = [set((x - 1, y + 1, h) for x, y, h, c in tr) for tr in strip]
    require((1, 5, 0) in before[11] & before[12])
    checks = {}
    cases = []
    for t in range(1, 20):
        d = f.copy()
        tr = home(f)
        require(len(tr) % 8 == 4 and (t > 12 or len(tr) > 4))
        require(not any(faults(f)) and bad(f) == defects)
        require(len(set(e[:3] for e in tr)) == len(tr))
        obs = [(x + 1, y - 1, h, c) for x, y, h, c in projection(tr, 4)]
        require(obs == (strip[t - 1] if t <= 12 else strip[12] if t == 19 else []), t)
        if t == 12 or t == 19:
            require((1, 5, 0) in [p[:3] for p in tr])
        if 13 <= t <= 18:
            require(len(tr) == 4)
        order = [q[:3] for q in tr if -3 <= q[0] <= 2 and 0 <= q[1] <= 3]
        require(order[0] == (0, 0, 0) and len(order) <= 48)
        rank = {p: j for j, p in enumerate(order)}
        previous = {p: r for r, p in zip(order, order[1:])}
        if t <= 12:
            require(pair(f) in EDGES[pair(d)])
        checks[t] = d, rank, previous
        cases.append(
            dict(
                group=g,
                template=k,
                control="repaired" if change else "previous",
                trip=t,
                pair=pair(d),
                length=len(tr),
                central=sum((x, y) in ((0, 0), (1, 0)) for x, y, h, c in tr),
                window=len(order),
                inlet=obs[0][0] - 1 if obs else "",
                shared=int((1, 5, 0) in [p[:3] for p in tr]),
            )
        )
    if labels:
        vals = set()

        @lru_cache(None)
        def label(t, p):
            d = checks[t][0]
            return alignment(d, p) == alignment(d, (0, 0, 0))

        for key, n in labels.items():
            typ, t, x, y, *tail = key
            d, pos, prev = checks[t]
            z = (x, y, *tail)
            if typ == "digit":
                v = d[ix(x, y)] == tail[0]
            elif typ == "left":
                v = 1 <= d[ix(x, y)] <= 4
            elif typ == "visit":
                v = z in pos
            elif typ == "phase":
                v = label(t, z)
            elif typ == "atleast":
                v = pos.get(z[:3], 0) >= tail[-1]
            elif typ == "predecessor":
                v = prev.get(z[:3]) == z[3:]
            elif typ == "down":
                v = z in pos and (
                    (z[2] + (-1 if 1 <= d[ix(x, y)] <= 4 else 1)) % 4 == 2
                )
            else:
                raise ValueError(key)
            vals.add(n if v else -n)
        lookup = {n: k for k, n in labels.items()}
        for j, row in enumerate(clauses):
            if not any(v in vals for v in row):
                raise ValueError((g, change, j + 1, [(z, lookup[abs(z)]) for z in row]))
    return cases


def test(many=False, write=False):
    keys = {}
    count, clauses = build(19, 2, 1, 0, -3, keys=keys)
    require(count == len(keys))
    data = []
    for g in [65, 66, 76] if not many else [*range(65, 91), *range(130, 141)]:
        k = setting(g)[0]
        for m in (0, 1):
            cases = verify(g, k, m, keys if k == g else None, clauses)
            if k == g:
                print(
                    "Passed",
                    g,
                    m,
                    "assigned",
                    count,
                    "checked",
                    len(clauses),
                    "visits",
                    sum(q["central"] for q in cases[:12]),
                    flush=True,
                )
            data += cases
    print("Replayed", len(data) // 19, "complete controls")
    if write:
        with (P.parent / "data/positive.csv").open("w") as out:
            w = csv.DictWriter(out, fieldnames=list(data[0]), lineterminator="\n")
            w.writeheader()
            w.writerows(data)


if __name__ == "__main__":
    test("--all" in sys.argv, "--write" in sys.argv)
