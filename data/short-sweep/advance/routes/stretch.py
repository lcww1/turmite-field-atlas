"""After both frozen scores, locate separated versions of the 40-move switch."""

import csv
import four
from four import ground, patches, basis, double
from extras import *


def records():
    out = {}
    for e in csv.DictReader((ROOT / "twenty/fresh20.csv").open()):
        if e["new"] != "0":
            continue
        w, t, a = read(ROOT / "twenty/tests" / (e["rule"] + ".proof"))
        p = len(t)
        assert p not in out
        if p != 2236:
            ((cut, rows),) = frames(t)
        else:
            h = x = y = 0
            trace = []
            # Determine the orientation from displacement, without fitting any turns.
            for h0 in range(4):
                h = h0
                x = y = 0
                trace = []
                for c in t:
                    d = (h + (1 if c == "R" else -1)) % 4
                    trace.append((x, y, h, d))
                    x += DX[d]
                    y += DY[d]
                    h = d
                if (x, y, h) == (-4, 4, h0):
                    break
            assert (x, y, h) == (-4, 4, h0)
            cut = 665
            x0, y0, d, _ = trace[cut]
            assert d == 2
            levels = defaultdict(list)
            for j in range(cut, cut + p):
                x, y, h, g = trace[j % p]
                levels[x + y - x0 - y0].append((x - x0 - 4 * (j >= p), h, g))
            assert min(levels) == 0 and levels[0] == ground
            rows = [levels[i] for i in range(len(levels))]
        out[p] = w, t, a, cut, rows
    assert set(out) == {360, 568, 588, 592, 808, 2236}
    return out


OBS = records()
# Left and right boundary rows, horizontal separation added, start and end states.
PATCH = {588: (10, 22, 0, 0, 0), 808: (18, 20, 12, 0, 1), 2236: (14, 24, 6, 1, 0)}
RANK = {588: 18, 808: 0, 2236: 15}


def shifted(p, u, v):
    a, b, z, _, _ = PATCH[p]
    j = patches[u, v]
    middle = [[(x + z * (x >= 2), h, g) for x, h, g in row] for row in basis[j : j + 2]]
    return [double(r) for r in middle] if p == 2236 else middle


def variant(p, n, rank):
    if n < 0 or not 0 <= rank < 2**n:
        raise ValueError("Rank outside the family")
    a, b, z, u, end = PATCH[p]
    original = OBS[p][-1]
    rows = original[:a]
    for i in range(n + 1):
        if i == n:
            v = end
        else:
            rank, v = divmod(rank, 2)
        rows += shifted(p, u, v)
        u = v
    rows += original[b:]
    return rows


def prepare_longer(w, rows):
    assert (w * 17).startswith(OBS[2236][0][:17])
    assert rows[0] == ground
    p = sum(map(len, rows))
    x = y = 0
    d = 2
    used = [0] * len(rows)
    tt = []
    lines = defaultdict(list)
    for j in range(p):
        level = x + y
        assert 0 <= level < len(rows)
        a, h, g = rows[level][used[level]]
        assert (x, d) == (a, h)
        used[level] += 1
        lines[level, x % 4].append((x, j))
        tt.append("R" if (g - h) % 4 == 1 else "L")
        d = g
        x += DX[d]
        y += DY[d]
    assert (x, y, d) == (-4, 4, 2)
    assert used == list(map(len, rows))
    old = [None] * p
    cells = []
    t = "".join(tt)
    assert (t + t).find(t, 1) == p
    for (q, _), items in lines.items():
        assert len(items) <= 17
        items.sort()
        for j, (x, i) in enumerate(items):
            old[i] = j % len(w)
            assert w[old[i]] == t[i]
        for x in range(items[0][0], items[-1][0] + 1, 4):
            k = sum(a < x for a, j in items) % len(w)
            if k:
                cells.append([-x, x - q, k])
    se = dict(
        rule=w,
        period=p,
        head=[0, 0, 0],
        drift=[4, -4],
        cells=sorted(cells),
        turns=t,
        reads=old,
    )
    four.check(se, 5)
    return se


class Alternate(Routes):
    """The identical 104-move alternate ending is valid across H."""

    def __init__(self):
        table, self.edges = reconnect()
        self.edges += cap(table, 523, 1, 13, sample(W484)[-9:], 960)
        self.adj = defaultdict(list)
        labels = defaultdict(list)
        for i, e in enumerate(self.edges):
            u, v, a, b, dx, m, r = e
            check_edge(e, table, H)
            if i >= 190:
                check_edge(e, table, H[:13])
            self.adj[u].append(i)
            for t, k in labels[u, signs(r)]:
                assert (not m and a < t) or (not k and t < a)
            labels[u, signs(r)].append((a, m))
        self.name = "alternate"


def physical(p, n, rank, w):
    r = variant(p, n, rank)
    if p == 2236:
        return prepare_longer(w, r)
    se = seed(w, r)
    replay(se, 5)
    return se


if __name__ == "__main__":
    import argparse

    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--family", type=int, choices=PATCH, default=2236)
    cli.add_argument("--n", type=int, default=4)
    cli.add_argument("--rank", type=int, default=15)
    cli.add_argument("--word")
    cli.add_argument("--save", type=Path)
    opt = cli.parse_args()
    se = physical(opt.family, opt.n, opt.rank, opt.word or OBS[opt.family][0])
    print(se["rule"], se["period"], opt.rank, "of", 2**opt.n)
    if opt.save:
        opt.save.write_text(json.dumps(se, separators=(",", ":")) + "\n")
