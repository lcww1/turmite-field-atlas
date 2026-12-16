"""Recognise recorded orders or select a zero-based rank to get a painted seed."""

from model import *


def profile(word):
    opening = (word * 16)[:16]
    for name in ("first", "second", "third", "base"):
        if opening.startswith(profiles[name]):
            return name
    raise ValueError("Rule does not start with the required decisions")


class Routes:
    def __init__(self, name):
        _, self.edges = build(name)
        self.name = name
        self.adj = defaultdict(list)
        for i, e in enumerate(self.edges):
            self.adj[e[0]].append(i)

    def options(self, u, z):
        for i in self.adj[u]:
            _, v, a, b, dx, m, row = self.edges[i]
            if z >= a and (m or z == a):
                yield i, v, z - a + b, dx, row, z - a

    @lru_cache(None)
    def count(self, u, z, budget):
        if budget < 0:
            return 0
        if u == 0:
            return int(z == 0 and budget == 0)
        return sum(
            self.count(v, w, budget - len(row))
            for _, v, w, x, row, _ in self.options(u, z)
        )

    def ways(self, period):
        return self.count(1, 0, period - 3)

    def select(self, period, rank):
        if not 0 <= rank < self.ways(period):
            raise ValueError("Rank out of range")
        u, z, x, p = 1, 0, 0, period - 3
        rows = [[(0, 2, 1), (0, 2, 1), (1, 2, 1)]]
        ids = []
        while u:
            for i, v, w, dx, row, d in self.options(u, z):
                n = self.count(v, w, p - len(row))
                if rank < n:
                    break
                rank -= n
            else:
                raise AssertionError("No next row")
            ids.append(i)
            rows.append([(a + x + d * m, h, g) for a, h, g, m in row])
            u, z, x, p = v, w, x + dx, p - len(row)
        assert rank == p == z == 0
        return rows, ids

    def match(self, turns):
        found = []
        for cut, rows in frames(turns):
            u, z, x, p = 1, 0, 0, len(turns) - 3
            ids = []
            for r in rows[1:]:
                for i, v, w, dx, row, d in self.options(u, z):
                    if r == [(a + x + d * m, h, g) for a, h, g, m in row]:
                        break
                else:
                    break
                ids.append(i)
                u, z, x, p = v, w, x + dx, p - len(row)
            else:
                if u == z == p == 0:
                    found.append((cut, rows, ids))
        assert len(found) <= 1
        return found[0] if found else None

    def identify(self, turns):
        found = self.match(turns)
        if not found:
            return None
        cut, rows, ids = found
        u, z, p, rank = 1, 0, len(turns) - 3, 0
        for i in ids:
            for j, v, w, dx, row, d in self.options(u, z):
                if i == j:
                    break
                rank += self.count(v, w, p - len(row))
            else:
                raise AssertionError()
            u, z, p = v, w, p - len(row)
        assert self.select(len(turns), rank) == (rows, ids)
        return cut, rank, ids


def family(ids, graph):
    for i in ids:
        u, v, a, b, dx, m, row = graph.edges[i]
        if v == 600:
            return "424"
        if v == 620:
            return "552"
        if v == 518:
            return f"908 via {u}"
    return "nine"


def seed(word, rows):
    """Choose the painted cells using virtual earlier translations."""
    assert set(word) == set("LR")
    p = sum(map(len, rows))
    x = y = 0
    d = 2
    pos = [0] * len(rows)
    turns = []
    rays = defaultdict(list)
    for t in range(p):
        level = x + y
        assert 0 <= level < len(rows)
        a, h, g = rows[level][pos[level]]
        pos[level] += 1
        assert (a, h) == (x, d)
        turns.append("R" if (g - h) % 4 == 1 else "L")
        rays[level, x % 2].append((x, t))
        x += DX[g]
        y += DY[g]
        d = g
    assert pos == list(map(len, rows))
    assert (x, y, d) == (-2, 2, 2)
    turns = "".join(turns)
    assert (turns * 2).find(turns, 1) == p
    reads = [None] * p
    cells = []
    for (level, parity), visits in rays.items():
        visits.sort()
        for i, (x, t) in enumerate(visits):
            reads[t] = i % len(word)
            assert turns[t] == word[reads[t]]
        for x in range(visits[0][0], visits[-1][0] + 1, 2):
            k = sum(a < x for a, _ in visits) % len(word)
            if k:
                cells.append([-x, x - level, k])
    return dict(
        rule=word,
        period=p,
        drift=[2, -2],
        head=[0, 0, 0],
        cells=sorted(cells),
        turns=turns,
        reads=reads,
    )


def replay(se, cycles):
    m = se["rule"]
    board = {complex(x, y): k for x, y, k in se["cells"]}
    assert len(board) == len(se["cells"])
    p = 0j
    h = 1j
    for k in range(cycles):
        assert p == (2 - 2j) * k and h == 1j
        for old, side in zip(se["reads"], se["turns"], strict=True):
            t = board.get(p, 0)
            assert t % len(m) == old and m[old] == side
            board[p] = t + 1
            h *= 1j if side == "L" else -1j
            p += h
    assert p == (2 - 2j) * cycles and h == 1j


def compare(graph, word, turns, reads):
    result = graph.identify(turns)
    if result is None:
        return None
    cut, rank, ids = result
    rows, again = graph.select(len(turns), rank)
    assert ids == again
    se = seed(word, rows)
    assert se["turns"] == turns[cut:] + turns[:cut]
    assert se["reads"] == reads[cut:] + reads[:cut]
    replay(se, 3)
    return cut, rank, family(ids, graph), se


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser()
    parser.add_argument("word")
    parser.add_argument("period", type=int)
    parser.add_argument("--rank", type=int, default=-1)
    parser.add_argument("--save", type=Path)
    a = parser.parse_args()
    G = Routes(profile(a.word))
    count = G.ways(a.period)
    i = a.rank if a.rank != -1 else count - 1
    print(G.name, a.period, count, "orders")
    if not count:
        raise SystemExit(0)
    rows, ids = G.select(a.period, i)
    result = seed(a.word, rows)
    replay(result, 5)
    print("Rank", i, "terminal", family(ids, G), "painted", len(result["cells"]))
    if a.save:
        a.save.write_text(json.dumps(result, separators=(",", ":")) + "\n")
