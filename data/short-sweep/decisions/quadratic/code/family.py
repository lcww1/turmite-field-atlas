"""Check the variable rows and construct a witness.
Run from this folder with Python 3.10 or later, with assertions enabled.
Only the standard library, check_graph.py and graph.json are required.
"""

from collections import defaultdict
from functools import lru_cache
from pathlib import Path
import argparse
import json
import check_graph as cg

V, E = json.loads(Path("graph.json").read_text())
DX, DY = (0, 1, 0, -1), (1, 0, -1, 0)
A = (57, 63)
B = (60, 76)
SPECIAL = (168, 216, 232, 280)
ADJ = defaultdict(list)
for i, (a, b, d, row) in enumerate(E):
    ADJ[a].append(i)


def translate(x, n):
    return x - n if x <= -6 else x


def transform(sig, n):
    return [[translate(x, n), *z] for x, *z in sig]


def row_proof(id):
    # Every boundary occurrence must move in the same cluster as its departure.
    a, b, d, row = E[id]
    assert a > 0 and b > 0
    lo, hi = [], []
    for x, h, g in row:
        for level, p, u in [(h >= 2, x - DX[h], h), (g < 2, x, g)]:
            rel = p - (d if level else 0)
            assert (rel <= -6) == (x <= -6)
            (hi if level else lo).append([rel, u])
    assert lo == V[a] and hi == V[b]
    # The order on x is fixed. Parity of the translated group depends only on n mod 2.
    for parity in (0, 1):
        r = transform(row, parity)
        for lane in (0, 1):
            visits = sorted(
                (x, j, "R" if (g - h) % 4 == 1 else "L")
                for j, (x, h, g) in enumerate(r)
                if x % 2 == lane
            )
            assert cg.S.startswith("".join(t for _, _, t in visits))


@lru_cache(None)
def paths(a, b, length):
    if length == 0:
        return [()] if a == b else []
    if a == b or length < 0:
        return []
    return [(i,) + p for i in ADJ[a] for p in paths(E[i][1], b, length - len(E[i][3]))]


def templates():
    counts = cg.check("graph.json")
    assert sum(counts.values()) == 2962074298 and len(counts) == 120
    assert [counts[x] for x in SPECIAL] == [1, 1, 5, 5]
    moving = set()

    def choices(i, j, cost, n, height, variable=True):
        pp = paths(i, j, cost)
        assert len(pp) == n and len(set(pp)) == n
        for p in pp:
            assert len(p) == height
            if variable:
                moving.update(p)
        return pp

    data = {}
    data["small"] = {p: paths(0, -1, p) for p in SPECIAL}
    data["left"] = [
        [choices(0, i, 109 + 48 * p, 2, 8 + 4 * p, False) for i in A] for p in range(2)
    ]
    data["right"] = [choices(i, -1, 147, 1, 12, False)[0] for i in B]
    data["advance"] = [
        [choices(i, V.index(transform(V[j], 3)), 32, 1, 2)[0] for j in A] for i in A
    ]
    data["return"] = [
        [choices(V.index(transform(V[i], 1)), j, 32, 1, 2)[0] for j in B] for i in B
    ]
    data["middle"] = [
        [[choices(i, j, 40 + 32 * r, u, 3 + 2 * r) for j in B] for i in A]
        for r, u in enumerate([2, 5, 10])
    ]
    for i in moving:
        row_proof(i)
    print(
        "Checked",
        len(moving),
        "moving rows, all port shifts, both parities and all template counts.",
    )
    return data


def count(k, r):
    return (16, 40, 80)[r] * 16**k


def compose(data, n, p=0, index=0, extra=False):
    """n is the parameter in 168+48p+64n. extra selects 328+48p+128n."""
    assert n >= 0 and p in [0, 1] and index >= 0
    period = 328 + 48 * p + 128 * n if extra else 168 + 48 * p + 64 * n
    if not extra and n < 2:
        return period, [(id, 0) for id in data["small"][period][index]]
    k, r = (n, 1) if extra else (n // 2 - 1, 2 * (n % 2))
    assert index < count(k, r)

    def take(base=2):
        nonlocal index
        index, v = divmod(index, base)
        return v

    result = []

    def push(path, z):
        result.extend((i, z) for i in path)

    a = take()
    push(data["left"][p][a][take()], 0)
    for i in range(k):
        j = take()
        push(data["advance"][a][j], 3 * i)
        a = j
    b = take()
    pool = data["middle"][r][a][b]
    push(pool[take(len(pool))], 3 * k)
    for i in reversed(range(3 * k)):
        j = take()
        push(data["return"][b][j], i)
        b = j
    push(data["right"][b], 0)
    assert index == 0 and len(result) == 23 + 4 * p + 2 * r + 8 * k
    return period, result


def graph_chain(index):
    """Zero-based rank in the finite graph. This numbering is separate from family ranks."""

    @lru_cache(None)
    def ways(a):
        return 1 if a == -1 else sum(ways(E[i][1]) for i in ADJ[a])

    assert 0 <= index < ways(0)
    i = 0
    chain = []
    while i != -1:
        for id in ADJ[i]:
            j = E[id][1]
            if index < ways(j):
                chain.append((id, 0))
                i = j
                break
            index -= ways(j)
        else:
            raise ValueError("No outgoing edge")
    return sum(len(E[id][3]) for id, _ in chain), chain


def witness(plan, word, periods=2):
    assert word and set(word) <= set("LR") and (word * 9).startswith(cg.S)
    P, recipe = plan
    rows = []
    anchor = 0
    required = None
    for id, z in recipe:
        a, b, d, row = E[id]
        assert required == (transform(V[a], z) if a else None)
        rows.append([(x + anchor, h, g) for x, h, g in transform(row, z)])
        anchor += d
        required = transform(V[b], z) if b != -1 else None
    assert required is None and P == sum(map(len, rows))
    next_event = [0] * len(rows)
    x = y = 0
    d = 2
    trace = []
    rays = defaultdict(list)
    for t in range(P):
        level = x + y
        assert 0 <= level < len(rows)
        u, h, g = rows[level][next_event[level]]
        next_event[level] += 1
        assert (x, d) == (u, h)
        rays[level, x % 2].append((x, t))
        trace.append("R" if (g - h) % 4 == 1 else "L")
        x += DX[g]
        y += DY[g]
        d = g
    assert (x, y, d) == (-2, 2, 2) and next_event == list(map(len, rows))
    turns = "".join(trace)
    assert (turns * 2).find(turns, 1) == P
    # Rotate by 180 degrees to normalise the initial heading to north.
    init = {}
    read = [None] * P
    for (level, lane), v in rays.items():
        v.sort()
        assert len(v) <= 9
        for rank, (x, t) in enumerate(v):
            assert turns[t] == cg.S[rank]
            read[t] = rank % len(word)
        for x in range(v[0][0] + 2, v[-1][0] + 1, 2):
            previous = sum(u < x for u, t in v)
            value = previous % len(word)
            if value:
                init[-x, x - level] = value
    board = init.copy()
    x = y = d = 0
    for t in range(P * periods):
        c = board.get((x, y), 0)
        assert c == read[t % P] and word[c] == turns[t % P]
        board[x, y] = (c + 1) % len(word)
        d = (d + (1 if word[c] == "R" else 3)) % 4
        x += DX[d]
        y += DY[d]
        if (t + 1) % P == 0:
            r = (t + 1) // P
            assert (x, y, d) == (2 * r, -2 * r, 0)
    return dict(
        rule=word,
        period=P,
        drift=[2, -2],
        head=[0, 0, 0],
        cells=sorted([[x, y, c] for (x, y), c in init.items()]),
        turns=turns,
        reads=read,
    )


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable Python assertions")
    a = argparse.ArgumentParser()
    a.add_argument("--n", type=int, default=2)
    a.add_argument("--p", type=int, choices=[0, 1], default=0)
    a.add_argument("--extra", action="store_true")
    a.add_argument("--graph", action="store_true")
    a.add_argument("--word", default="LLRLRRL")
    a.add_argument("--index", type=int, default=0, help="Zero-based")
    a.add_argument("--save", type=Path)
    z = a.parse_args()
    data = templates()
    example = witness(
        graph_chain(z.index) if z.graph else compose(data, z.n, z.p, z.index, z.extra),
        z.word,
    )
    print(
        "Least period",
        example["period"],
        "drift",
        example["drift"],
        "initially painted sites",
        len(example["cells"]),
    )
    if z.save:
        z.save.write_text(json.dumps(example, separators=(",", ":")) + "\n")
