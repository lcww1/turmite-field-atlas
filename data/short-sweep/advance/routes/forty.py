"""Explore two 40-move switches in new blank cycles after scoring them."""

from routes import *

P15 = B[:15]
assert P15 == "LLRLRRLLLRLLLLL"
W1 = "LLRLRRLLLRLLLLLRLLR"
W2 = "LLRLRRLLLRLLLLLRRLL"


def sample(w):
    wd, s, old = read(ROOT / "tests" / (w + ".proof"))
    ((_, rows),) = frames(s)
    return rows


def upper(row):
    out = []
    for x, h, g in row:
        if h >= 2:
            out.append((x - DX[h], h))
        if g < 2:
            out.append((x, g))
    return tuple(out)


def pins(cross):
    tagged = [(-int(h >= 2), x + DX[h], h, False) for x, h in cross]
    return [tagged[j : j + 2] for j in range(0, len(tagged), 2)]


def exact(lo, hi, word):
    def fill(i, j, low, row):
        if i == len(lo) and j == len(hi):
            if low and scripts(row, word):
                yield tuple(row)
            return
        if low:
            if i == len(lo):
                return
            x, h = lo[i]
            i += 1
        else:
            if j == len(hi):
                return
            x, h = hi[j]
            j += 1
        x += DX[h]
        for back, seq, z in ((True, lo, i), (False, hi, j)):
            if z >= len(seq):
                continue
            y, g = seq[z]
            if x == y and (g - h) % 2:
                yield from fill(
                    i + back, j + (not back), back, row + [(x, h, g, False)]
                )

    return fill(0, 0, True, [])


def rows_for(ids):
    d = Routes("base")
    u, x, z = 1, 0, 0
    rows = []
    for j in ids:
        ((_, u, z, dx, row, k),) = [a for a in d.options(u, z) if a[0] == j]
        rows.append([(x + a + k * t, h, g) for a, h, g, t in row])
        x += dx
    return rows


def packets():
    starts = [sample(w) for w in (W1, W2)]
    chart = {(): 0, ((0, 1), (0, 2), (0, 1), (1, 2), (1, 1), (-2, 2)): 1}
    for rows in starts:
        for row in rows[1:]:
            top = upper(row)
            chart.setdefault(top, len(chart))
    table = {j: pins(ports) for ports, j in chart.items()}
    edges = []
    for lo, u in sorted(chart.items(), key=lambda pair: pair[1]):
        if u:
            for hi, v in sorted(chart.items(), key=lambda pair: pair[1]):
                for row in exact(lo, hi, P15):
                    edges.append((u, v, 0, 0, 0, False, row))
    # The alternative long foundation from the common nine-letter graph.
    alt = rows_for([0, 2, 57, 58, 59, 60, 61])
    assert upper(alt[0]) == upper(starts[0][1])
    u = chart[upper(alt[0])]
    for j, row in enumerate(alt[1:], 2):
        dx = 0
        if j == len(alt):
            v = chart[upper(starts[0][3])]
            dx = 2
        else:
            v = len(table)
            table[v] = pins(upper(row))
        edges.append(
            (u, v, 0, 0, dx, False, tuple((x, h, g, False) for x, h, g in row))
        )
        u = v
    assert len(set((u, signs(row)) for u, v, a, b, s, m, row in edges)) == len(edges)
    for e in edges:
        check_edge(e, table, P15)
    return table, edges


class Switch(Routes):
    def __init__(self):
        _, self.edges = packets()
        self.adj = defaultdict(list)
        self.name = "forty"
        for i, e in enumerate(self.edges):
            self.adj[e[0]].append(i)


def count(period):
    again, rem = divmod(period - 332, 40)
    if rem == 8:
        again -= 1
    if again < 0 or rem not in (0, 8):
        return 0
    return 8 * 2**again


if __name__ == "__main__":
    import argparse

    p = argparse.ArgumentParser()
    p.add_argument("--word", default=P15[:13])
    p.add_argument("--period", type=int, default=1092)
    p.add_argument("--rank", type=int, default=0)
    p.add_argument("--save", type=Path)
    a = p.parse_args()
    if not (a.word * 15).startswith(P15):
        p.error("Choose a palette extending the first fifteen decisions")
    g = Switch()
    assert count(a.period) == g.ways(a.period)
    rows, _ = g.select(a.period, a.rank)
    se = seed(a.word, rows)
    replay(se, 10)
    print(
        a.word,
        a.period,
        a.rank,
        "of",
        count(a.period),
        "orders",
        len(se["cells"]),
        "painted",
    )
    if a.save:
        a.save.write_text(json.dumps(se, separators=(",", ":")) + "\n")
