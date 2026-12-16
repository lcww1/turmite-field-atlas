"""A stronger uniform bound via weighted returns. See METHOD.md.

Use standard integer arithmetic only. This is a mathematical proof with
executable checks, separate from the kernel-checked lower bound.
"""

from link import Full, ROOT, H, seed, replay
from collections import defaultdict
from itertools import product
from pathlib import Path
import argparse, json

CONTROLS = (60, 30, 9, 522)
PHASE = {60: 0, 30: 0, 9: 6, 522: 3}
X = {
    60: (10000000, 7937005, 6299605),
    30: (4312022, 3422454, 2716403),
    9: (4104874, 3258040, 2585908),
    522: (623485, 494861, 392771),
}
N, M = 10725835, 10000000
WIDTH, START, SHIFT, LIMIT = 83, 2000, 120, 5720
STEMS = [(0, 1, 3), (0, 2, 57, 58, 59, 60, 61)]
OUT = {(4, 4): (7, 56), (4, 16): (5, 37), (16, 4): (41, 56), (16, 16): (39, 37)}
BRIDGE = {296: (46, 102, 104), 388: (38, 17, 21, 76, 81, 145, 53, 151, 153)}
TAIL = {60: (106, 107), 76: (119, 120)}
END = (66, 67, 69, 70, 30, 32, 33, 34, 35, 36)


def counts(g, limit):
    """Forward recurrence, independently of Routes.count and rank selection."""
    rows = [defaultdict(int) for _ in range(limit + 1)]
    rows[3][1, 0] = 1
    t = []
    for p, row in enumerate(rows):
        t.append(row.get((0, 0), 0))
        for (u, z), n in row.items():
            for i in g.adj[u]:
                _, v, a, b, x, m, r = g.edges[i]
                q = p + len(r)
                if q <= limit and (z == a or (m and z >= a)):
                    rows[q][v, z - a + b] += n
        row.clear()
    return t


def collapsed(u):
    return 60 if u == 76 else u


def arrows(g, start):
    """Follow only movable edges and stop at the first visit to any control."""
    stack = [(start, 0, 0, 0, ())]
    while stack:
        u, used, cost, need, path = stack.pop()
        for i in g.adj[u]:
            _, v, a, b, dx, m, row = g.edges[i]
            if not m:
                continue
            d, c, guard, trace = (
                used + a - b,
                cost + len(row),
                max(need, a + used),
                path + (i,),
            )
            if collapsed(v) in CONTROLS:
                q = 3 * c + 32 * d - PHASE[collapsed(start)] + PHASE[collapsed(v)]
                delay, rem = divmod(q, 8)
                assert 0 < delay <= WIDTH and rem == 0 and guard <= 7 + d and d > 0
                yield v, d, delay, trace
            else:
                assert len(trace) < 10
                stack.append((v, d, c, guard, trace))


def walk(g, start, z, route, mobile=False):
    u, cost = start, 0
    for i in route:
        w, v, a, b, dx, m, r = g.edges[i]
        assert w == u and (m or (not mobile and z == a)) and z >= a
        cost += len(r)
        u, z = v, z - a + b
    return u, z, cost


class Returns:
    def __init__(self):
        g = self.g = Full()
        self.arcs = {u: list(arrows(g, u)) for u in (*CONTROLS, 76)}
        assert [a[:3] for a in self.arcs[60]] == [a[:3] for a in self.arcs[76]]
        assert sum(map(len, self.arcs.values())) == 21
        for k, stem in enumerate(STEMS):
            assert walk(g, 1, 0, stem) == (4, 1, 42 + 48 * k)
        for (u, v), route in OUT.items():
            assert walk(g, u, 3 + int(u == 4), route, True) == (v, 6 + int(v == 4), 32)
            if u == 4:
                assert walk(g, u, 1, route, True) == (v, 3 + int(v == 4), 32)
        for p, route in BRIDGE.items():
            assert route[0] not in (OUT[16, 4][0], OUT[16, 16][0])
            assert walk(g, 16, 6, route, True) == (60, 7, p - 45 - 64 - 147)
        for u, route in TAIL.items():
            assert walk(g, u, 7, route + END) == (0, 0, 147)
        self.f = {u: [int(u == 60)] for u in CONTROLS}

    def terms(self, u, j):
        for v, d, m, path in self.arcs[u]:
            q, r = divmod(d + (j - m) % 3, 3)
            assert r == j % 3
            yield v, m, q, path

    def extend(self, last):
        for j in range(len(self.f[60]), last + 1):
            for u in CONTROLS:
                self.f[u].append(
                    sum(
                        self.f[collapsed(v)][j - m] << q
                        for v, m, q, _ in self.terms(u, j)
                        if m <= j
                    )
                )

    def alternatives(self, p):
        base = 296 if p % 8 == 0 else 388
        if p % 4 or p < base:
            raise ValueError("Expected an admissible period")
        j = 3 * ((p - base) // 8)
        self.extend(j)
        return base, j, self.f[60][j] + (self.f[60][j - 18] if j >= 18 else 0)

    def select(self, p, rank):
        """Decode an order among S_B[J]. For small P that subset can be empty."""
        base, j, n = self.alternatives(p)
        if not 0 <= rank < n:
            raise ValueError(f"Rank must be between 0 and {n - 1}")
        alt = int(rank >= self.f[60][j])
        if alt:
            rank -= self.f[60][j]
            j -= 18
        bits, back = [], []
        u = 60
        while j:
            for v, m, q, path in self.terms(u, j):
                if j < m:
                    continue
                block = self.f[collapsed(v)][j - m] << q
                if rank < block:
                    for _ in range(q):
                        rank, bit = divmod(rank, 2)
                        bits.append(bit)
                    back.extend(path)
                    u, j = v, j - m
                    break
                rank -= block
            else:
                raise AssertionError("Broken recurrence")
        assert rank == 0 and u in TAIL
        route = list(STEMS[alt])
        a = 4
        for bit in bits + [1, 1]:
            v = 16 if bit else 4
            route.extend(OUT[a, v])
            a = v
        route += list(BRIDGE[base]) + back + list(TAIL[u] + END)
        assert walk(self.g, 1, 0, route) == (0, 0, p - 3)
        rows = [[(0, 2, 1), (0, 2, 1), (1, 2, 1)]]
        u, z, x = 1, 0, 0
        for i in route:
            _, u, a, b, dx, _, r = self.g.edges[i]
            rows.append([(x + y + (z - a) * t, h, g) for y, h, g, t in r])
            z, x = z - a + b, x + dx
        return rows

    def verify(self):
        # Exponential subsolution of each delayed return recurrence.
        for u, i in product(CONTROLS, range(3)):
            lhs = sum(
                (1 << q) * X[collapsed(v)][(i - m) % 3] * N ** (WIDTH - m) * M**m
                for v, m, q, _ in self.terms(u, i)
            )
            assert lhs > X[u][i] * N**WIDTH
        assert N**24 * 10000 > 53746 * M**24 and N**61 > 64 * M**61
        # P=388 gives the less favourable exponent offset.
        assert 3 * (872 - 388) >= 8 * (SHIFT + 61)
        assert 3 * (LIMIT + 4 - 388) >= 8 * START
        self.extend(START + WIDTH - 1)
        for u, j in product(CONTROLS, range(START, START + WIDTH)):
            s = self.f[u][j] + self.f[u][j - 18]
            assert s * M * M ** (j - SHIFT) >= X[u][j % 3] * N ** (j - SHIFT)
        # The finite initial range uses all joined paths instead.
        total = counts(self.g, LIMIT)
        assert not any(a for p, a in enumerate(total) if p % 4)
        assert total[868] == 0 and total[872] > 0
        for p in range(872, LIMIT + 1, 4):
            k = (p - 872) // 4
            assert total[p] ** 16 * 10000**k >= 64**16 * 53746**k
            assert self.alternatives(p)[2] <= total[p]
        # Independent physical replay on both sides of the threshold.
        for p in [296, 344, 388, 436, 872, 908, 5720, 5724, 5728, 6000, 6436]:
            n = self.alternatives(p)[2]
            assert n > 0
            for rank in sorted({0, n // 2, n - 1}):
                replay(seed(H[:12], self.select(p, rank)), 3)
        return total


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--period", type=int)
    parser.add_argument("--word", default=H[:12])
    parser.add_argument("--rank", type=int, default=0)
    parser.add_argument("--save", type=Path)
    a = parser.parse_args()
    r = Returns()
    if a.period is None:
        r.verify()
        print("Verified 12 inequalities, 332 base cases and 1,213 finite counts")
    else:
        assert (a.word * 14).startswith(H)
        print("Subset size", r.alternatives(a.period)[2])
        rows = r.select(a.period, a.rank)
        se = seed(a.word, rows)
        replay(se, 5)
        print("Painted cells", len(se["cells"]))
        if a.save:
            a.save.write_text(json.dumps(se, separators=(",", ":")) + "\n")
