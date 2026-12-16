"""Additional terminals and movable bridges for the nine-turn starting graph.

All angles use north, east, south, west. In the proof frame drift is (-2,2).
A counter value z measures excess separation between two clusters of crossings.
"""

from collections import defaultdict
from functools import lru_cache
from pathlib import Path
from itertools import pairwise, product
import json

if not __debug__:
    raise RuntimeError("Enable assertions")
ROOT = Path(__file__).resolve().parent
BASE = "LLRLRRLLL"
A = BASE + "RLLLRRL"
B = BASE + "RLLLLLL"
H = BASE + "RLLLL"
assert (A, B, H) == ("LLRLRRLLLRLLLRRL", "LLRLRRLLLRLLLLLL", "LLRLRRLLLRLLLL")
profiles = {"base": BASE, "first": A, "second": B, "third": H}
DX = (0, 1, 0, -1)
DY = (1, 0, -1, 0)


def frames(turns):
    """Canonical re-cut. Rotate coordinates, never reverse or reflect the turn order."""
    for h0 in range(4):
        h = h0
        x = y = 0
        trace = []
        for c in turns:
            d = (h + (1 if c == "R" else 3)) % 4
            trace.append((x, y, h, d))
            x += DX[d]
            y += DY[d]
            h = d
        if (x, y, h) != (-2, 2, h0):
            continue
        b = min(x + y for x, y, _, _ in trace)
        for k, (u, v, d, _) in enumerate(trace):
            if u + v != b or d != 2:
                continue
            rows = defaultdict(list)
            for j in range(k, k + len(turns)):
                x, y, h, g = trace[j % len(turns)]
                rows[x + y - b].append((x - u - 2 * (j >= len(turns)), h, g))
            if rows[0] == [(0, 2, 1), (0, 2, 1), (1, 2, 1)]:
                yield k, [rows[i] for i in range(len(rows))]


def read(p):
    text = p.read_text().splitlines()
    word, t, n, dx, dy, *rest = text[0].split()
    turns = text[2]
    old = [int(c, 36) for c in text[3]]
    assert len(old) == int(n) == len(turns)
    assert "".join(word[k] for k in old) == turns
    return word, turns, old


def original():
    table, edges = json.loads((ROOT / "inputs/bank.json").read_text())
    table = {int(k): [[tuple(p), tuple(q)] for p, q in v] for k, v in table.items()}
    out = []
    for u, v, a, b, s, m, pieces in edges:
        row = [
            (x, h, (h + (1 if right else 3)) % 4, stretch)
            for piece in pieces
            for (_, x, h, stretch), right in piece
        ]
        out.append((u, v, a, b, s, m, tuple(row)))
    return table, out


def check_edge(edge, table, opening):
    u, v, a, b, shift, m, row = edge
    assert a >= 0 and b >= 0 and row
    lo = []
    hi = []
    down = True
    for x, h, g, r in row:
        assert down == (h < 2) and (h - g) % 2
        (lo if down else hi).append((0, x, h, r))
        down = g >= 2
        (lo if down else hi).append((-1 if down else 1, x + DX[g], g, r))
    assert down
    assert lo == [
        (j, x + a * t, d, m and t) for pair in table[u] for j, x, d, t in pair
    ], (u, lo, table[u])
    assert hi == [
        (j + 1, x + shift + b * t, d, m and t)
        for pair in table[v]
        for j, x, d, t in pair
    ], (v, hi, table[v])
    assert all(u < v for u, h, g, t in row if not t for v, h, g, j in row if j)
    for delta in range(2):
        for parity in range(2):
            decisions = sorted(
                (x + t * delta, i, "R" if (g - h) % 4 == 1 else "L")
                for i, (x, h, g, t) in enumerate(row)
                if (x + t * delta) % 2 == parity
            )
            assert opening.startswith("".join(x[-1] for x in decisions))


def cap(table, start, z, x0, rows, label):
    output = []
    for j, row0 in enumerate(rows):
        v = label + j if j + 1 < len(rows) else 0
        row = tuple((x - x0, h, g, False) for x, h, g in row0)
        if v:
            assert v not in table
            ext = []
            for x, h, g, r in row:
                if h >= 2:
                    ext.append((-1, x, h, False))
                if g < 2:
                    ext.append((0, x + DX[g], g, False))
            table[v] = [ext[i : i + 2] for i in range(0, len(ext), 2)]
        output.append((start, v, z, 0, 0, False, row))
        start, z = v, 0
    return output


def top_mask(row):
    crosses = []
    for x, h, g in row:
        if h >= 2:
            crosses.append((x - DX[h], h))
        if g < 2:
            crosses.append((x, g))
    xs = sorted({x for x, h in crosses})
    dist, left = max((y - x, x) for x, y in pairwise(xs))
    gap = dist - 1
    shift = crosses[0][0] - gap
    assert crosses[0][0] > left
    pins = [
        (-int(h >= 2), x - shift - (x > left) * gap + DX[h], h, x > left)
        for x, h in crosses
    ]
    return [pins[i : i + 2] for i in range(0, len(pins), 2)]


def mask(ports):
    return [(x - DX[h], h, tag) for pair in ports for _, x, h, tag in pair]


def offsets(lo, hi, tag):
    """Each non-isolated group must have a crossing between the two levels."""
    assert any(
        (m == tag or n == tag) and (m != n or (g - h) % 2 == 0 or x + DX[h] != y)
        for (x, h, m), (y, g, n) in zip(lo[::2], lo[1::2])
    )
    return {
        x - y + (DX[h] if h < 2 else -DX[g])
        for x, h, m in lo
        for y, g, n in hi
        if m == tag == n and (h < 2) == (g < 2) and (h - g) % 2
    }


def scripts(row, opening):
    for delta, par in product(range(2), repeat=2):
        seq = sorted(
            (r, x, j, "R" if (g - h) % 4 == 1 else "L")
            for j, (x, h, g, r) in enumerate(row)
            if (x + delta * r) % 2 == par
        )
        if not opening.startswith("".join(z[-1] for z in seq)):
            return False
    return True


def movable(table, u, v, opening):
    lo, high = map(lambda x: mask(table[x]), (u, v))
    if len(lo) + len(high) > 4 * len(opening):
        return

    def assignments(i, j, low, row):
        if i == len(lo) and j == len(hi):
            if low and scripts(row, opening):
                yield row
            return
        if low:
            if i == len(lo):
                return
            x, h, t = lo[i]
            i += 1
        else:
            if j == len(hi):
                return
            x, h, t = hi[j]
            j += 1
        x += DX[h]
        for back, seq, k in ((True, lo, i), (False, hi, j)):
            if k >= len(seq):
                continue
            y, g, s = seq[k]
            if s == t and x == y and (g - h) % 2:
                yield from assignments(
                    i + back, j + (not back), back, row + ((x, h, g, t),)
                )

    def guard(mask):
        gaps = []
        for moving in (True, False):
            xs = sorted(set(x for x, _, t in mask if t == moving))
            gaps.append(max((y - x for x, y in pairwise(xs)), default=0) - (not moving))
        return max(gaps)

    for right, left in product(offsets(lo, high, True), offsets(lo, high, False)):
        dz = right - left
        hi = [(x + (right if m else left), g, m) for x, g, m in high]
        for row in assignments(0, 0, True, ()):
            a = max(
                guard(lo),
                guard(high) - dz,
                max(x for x, h, g, t in row if not t)
                - min(x for x, h, g, t in row if t)
                + 1,
            )
            yield (
                u,
                v,
                a,
                a + dz,
                left,
                True,
                tuple((x + a * t, h, g, t) for x, h, g, t in row),
            )


def build(name):
    table, edges = original()
    assert len(edges) == 157
    observed = {}
    for path in (ROOT / "inputs").glob("*.proof"):
        word, turns, reads = read(path)
        ((_, rows),) = frames(turns)
        observed[len(turns)] = rows
    if name == "first":
        edges += cap(table, 9, 8, 14, observed[424][19:], 600)
    if name == "second":
        edges += cap(table, 32, 10, 17, observed[552][25:], 620)
    if name in ("second", "third"):
        rows = observed[908]
        for j, u in enumerate(range(518, 526)):
            table[u] = top_mask(rows[24 + j])
        sources = {u for u, v, a, b, s, m, r in edges if m}
        more = []
        for u in sorted(sources):
            more += list(movable(table, u, 518, H))
        for u in range(518, 526):
            more += list(movable(table, u, u + 1 if u < 525 else 522, H))
        edges += sorted(more)
        # Row 46 uses the same edge as row 30. Branch on row 47.
        edges += cap(table, 523, 1, 25, rows[46:], 640)
    known = defaultdict(list)
    for e in edges:
        check_edge(e, table, profiles[name])
        u, v, a, b, s, m, row = e
        key = u, signs(row)
        for z, stretch in known[key]:
            assert (not m and a < z) or (not stretch and z < a), (e, known[key])
        known[key].append((a, m))
    return table, edges


def signs(row):
    return "".join("R" if (g - h) % 4 == 1 else "L" for x, h, g, *_ in row)


if __name__ == "__main__":
    for name in profiles:
        tab, edges = build(name)
        print(name, len(tab), len(edges))
