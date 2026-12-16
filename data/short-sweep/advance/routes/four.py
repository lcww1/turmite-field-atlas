"""The paired four-lane switch and its 1,584-step witness."""

from extras import *
from forty import rows_for
from collections import Counter, defaultdict

P16 = W1584[:16]
ground = [(x, 2, 1) for x in (0, 0, 1, -2, -2, -1)]


def capture():
    word, t, r = read(ROOT / "tests" / (W1584 + ".proof"))
    x = y = 0
    h = 2
    trace = []
    for c in t:
        g = (h + (1 if c == "R" else -1)) % 4
        trace.append((x, y, h, g))
        h = g
        x += DX[g]
        y += DY[g]
    assert (x, y, h) == (-4, 4, 2)
    cut = 550
    a, b, _, _ = trace[cut]
    rows = defaultdict(list)
    for j in range(cut, cut + len(trace)):
        x, y, h, g = trace[j % len(trace)]
        rows[x + y - a - b].append((x - a - 4 * (j >= len(trace)), h, g))
    assert min(rows) == 0 and rows[0] == ground
    return [rows[i] for i in range(len(rows))]


def double(r):
    return r + [(x - 2, h, g) for x, h, g in r]


raw = capture()
basis = sample(W2)
patches = {(0, 0): 16, (0, 1): 12, (1, 0): 10, (1, 1): 20}


def pair(a, b):
    i = patches[a, b]
    return [double(basis[i]), double(basis[i + 1])]


def construct(n, rank):
    if n < 0 or not 0 <= rank < 2**n:
        raise ValueError("Choose n>=0 and 0<=rank<2^n")
    rows = raw[:10]
    a = 0
    for j in range(n + 1):
        if j == n:
            b = 1
        else:
            rank, b = divmod(rank, 2)
        rows += pair(a, b)
        a = b
    rows += raw[24:]
    assert sum(map(len, rows)) == 1104 + 80 * n
    return rows


def prepare(w, rows):
    assert (w * 16).startswith(P16)
    assert rows[0] == ground
    x = y = 0
    h = 2
    p = sum(map(len, rows))
    t = []
    groups = defaultdict(list)
    indices = Counter()
    clocks = []
    for j in range(p):
        level = x + y
        assert 0 <= level < len(rows)
        if not level:
            clocks.append(j)
        a, d, g = rows[level][indices[level]]
        indices[level] += 1
        assert (x, h) == (a, d)
        t.append("R" if (g - h) % 4 == 1 else "L")
        groups[level, x % 4].append((x, j))
        x += DX[g]
        y += DY[g]
        h = g
    assert (x, y, h) == (-4, 4, 2)
    assert indices == {i: len(r) for i, r in enumerate(rows)}
    assert clocks[3] == p // 2 + 8
    cells = []
    old = [None] * p
    for (q, _), items in groups.items():
        assert len(items) <= 16
        items.sort()
        for j, (x, i) in enumerate(items):
            old[i] = j % len(w)
            assert w[old[i]] == t[i]
        for x in range(items[0][0], items[-1][0] + 1, 4):
            k = sum(a < x for a, j in items) % len(w)
            if k:
                cells.append([-x, x - q, k])
    t = "".join(t)
    assert (t * 2).find(t, 1) == p
    return dict(
        rule=w,
        period=p,
        head=[0, 0, 0],
        drift=[4, -4],
        cells=sorted(cells),
        turns=t,
        reads=old,
    )


def check(se, cycles):
    b = {complex(x, y): k for x, y, k in se["cells"]}
    w = se["rule"]
    pt = 0j
    d = 1j
    for j in range(cycles):
        assert (pt, d) == ((4 - 4j) * j, 1j)
        for v, c in zip(se["reads"], se["turns"], strict=True):
            prev = b.get(pt, 0)
            assert prev % len(w) == v and w[v] == c
            b[pt] = prev + 1
            d *= 1j if c == "L" else -1j
            pt += d
    assert (pt, d) == ((4 - 4j) * cycles, 1j)


def original():
    digits = [1, 1, 1, 1, 0, 1]
    rank = sum(t << j for j, t in enumerate(digits))
    rows = construct(6, rank)
    assert rows == raw
    se = prepare(W1584, rows)
    _, turns, reads = read(ROOT / "tests" / (W1584 + ".proof"))
    assert turns[550:] + turns[:550] == se["turns"]
    assert reads[550:] + reads[:550] == se["reads"]
    check(se, 20)
    return rank, se


if __name__ == "__main__":
    import argparse

    p = argparse.ArgumentParser()
    p.add_argument("--n", type=int, default=6)
    p.add_argument("--rank", type=int, default=47)
    p.add_argument("--word", default=W1584)
    p.add_argument("--save", type=Path)
    a = p.parse_args()
    se = prepare(a.word, construct(a.n, a.rank))
    check(se, 10)
    print(
        a.word,
        se["period"],
        a.rank,
        "of",
        2**a.n,
        "orders",
        len(se["cells"]),
        "painted",
    )
    if a.save:
        a.save.write_text(json.dumps(se, separators=(",", ":")) + "\n")
