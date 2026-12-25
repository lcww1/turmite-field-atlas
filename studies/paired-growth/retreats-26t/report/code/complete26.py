"""Continue the partially prescribed board with a finite solution to the residue tests.
Digit choices on visited cells are fixed. All extras are outside the tested trajectories."""

import sys, json
from pathlib import Path

sys.path.insert(0, "report/witness")
from lift import *
from columns import bad, column
from pairs import replay
from itertools import product


def finish(needed):
    # Variables are parity changes relative to the untouched directed edge.
    # Directions of edges adjacent to a vertex in compass order, independent of orientation.
    lo = min(x for x, y in needed) - 2
    hi = max(x for x, y in needed) + 2
    height = max(y for x, y in needed) + 3
    from pysat.solvers import Solver

    free = {}
    rows = {}
    sat = Solver(name="cadical195")
    sat.add_clause([-1])

    def edge(x, y, h):
        if h == 2:
            return edge(x, y - 1, 0)
        if h == 3:
            return edge(x - 1, y, 1)
        if h == 0 and y == -1 and x % 2 == 0 and x != 0:
            return 1
        if (h == 0 and y == height - 1) or (h == 1 and x in (lo - 1, hi)):
            return 1
        return free.setdefault((x, y, h), len(free) + 2)

    def edges(x, y):
        # a,b opposed incoming; c,d their respective right-turn exits
        u = (x + y) % 2
        return [edge(x, y, (u + k) % 4) for k in (2, 0, 1, 3)]

    area = list(product(range(lo, hi + 1), range(height)))
    for x, y in area:
        a, b, c, d = edges(x, y)
        for m, n, p, q in product([0, 1], repeat=4):
            if (
                m - p != n - q
                or (x, y) in needed
                and (
                    (m ^ n) != needed[x, y] % 2
                    or (m ^ p) != int(needed[x, y] in (2, 4))
                )
            ):
                sat.add_clause(
                    [-j if flag else j for j, flag in zip((a, b, c, d), (m, n, p, q))]
                )
    require(sat.solve(), "no consistent edge labelling")
    model = set(sat.get_model())

    def bit(z):
        return int(z in model)

    sat.delete()
    f = bytearray(20064)

    def set_at(x, y, n):
        f[ix(x, y)] = f[ix(x, -1 - y)] = n

    for x, y in area:
        a, b, c, d = edges(x, y)
        value = needed.get(
            (x, y), 1 if (bit(a) ^ bit(b)) else 2 if (bit(a) ^ bit(c)) else 0
        )
        set_at(x, y, value)
    require(not faults(f)[2], "parity")

    # Reserve unused odd x columns and even y rows for changes 0->6 or 0->8.
    # They keep the turn and both edge bits.
    def parts(v):
        v %= 10
        require(v % 2 == 0, v)
        return {0: [], 2: [6, 6], 4: [6, 8], 6: [6], 8: [8]}[v]

    for x in range(lo, hi + 1):
        if x % 2 or x == 0:
            continue
        for y, c in zip([66, 68], parts(-column(f, x))):
            set_at(x, y, c)
    for y in range(76):
        n = sum(f[ix(x, y)] * (-1) ** x for x in range(-55, 77))
        for x, c in zip([65, 67], parts(int(n))):
            set_at(x, y, c)
    require(not any(faults(f)) and not bad(f), "balance")
    return f


def reconstruct(r):
    g, N = r["group"], r["N"]
    require(r["closed"])
    s, logs = supplied(g, 13)
    interior = {(x, y): c for x, y, c in r["initial"]}
    a = bytearray(20064)
    for (x, y), c in (
        interior | {(x - 1, y + 1): c for (x, y), c in s.items()}
    ).items():
        a[ix(x, y)] = a[ix(x, -1 - y)] = c
    d = a.copy()
    fixed = {}
    paths = [home(d) for i in range(N)]
    for j, tr in enumerate(paths):
        require(len(tr) % 8 == 4 and len(set(p[:3] for p in tr)) == len(tr))
        require(
            [(x + 1, y - 1, h, c) for x, y, h, c in projection(tr, 4)]
            == (logs[j] if j < 12 else logs[-1] if j == N - 1 else []),
            j,
        )
        for x, y, h, c in tr:
            if y >= 0:
                require(y >= 4 or r["lo"] <= x <= r["hi"])
                fixed[x, y] = a[ix(x, y)]
    b = finish(fixed)
    require(not violations(b.copy(), N))
    f = b.copy()
    for i, tr in enumerate(paths, 1):
        require(home(f) == tr, i)
        require(not any(faults(f)) and not bad(f), i)
    _, start, end, delay = replay(b.copy())
    print("Verified", g, N, len(fixed), start, end, delay, [len(t) for t in paths])
    return [
        [x, y, b[ix(x, y)]] for y in range(76) for x in range(-55, 77) if b[ix(x, y)]
    ]


if __name__ == "__main__":
    for f in sys.argv[1:]:
        r = json.loads(Path(f).read_text().splitlines()[-1])
        a = reconstruct(r)
        (P / f"column-{r['group']}-{r['N']}.json").write_text(
            json.dumps(a, separators=(",", ":")) + "\n"
        )
