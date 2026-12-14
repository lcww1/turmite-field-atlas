"""Discovery only. Infer affine packet candidates on the indicated parameter cones."""

from collections import Counter
from functools import lru_cache
from itertools import groupby
from pathlib import Path
import json, sys

V = ((0, 1), (1, 0), (0, -1), (-1, 0))
J = 20


@lru_cache(None)
def actual(k):
    n = 6 * k + 3
    x = y = d = 0
    g = Counter()
    words = []
    waits = []
    states = {}
    time = 0
    for _ in range(200000):
        cx, cy = V[d]
        dx, dy = V[d - 1]
        cells = [(x, y), (x + dx, y + dy), (x + dx - cx, y + dy - cy), (x - cx, y - cy)]
        q, j = min(
            (min((2 - count) % n, (-1 - count) % n), i)
            for i, z in enumerate(cells)
            for count in [g[z]]
        )
        if y >= 8:
            z = x, y
            final = 0
            while y < 10:
                z = x, y
                old = g[z]
                right = old % n in (2, n - 1)
                g[z] += 1
                d = (d + (1 if right else -1)) % 4
                x += V[d][0]
                y += V[d][1]
                if right:
                    waits.append(final)
                    final = 0
                else:
                    final += 1
                time += 1
            words.append(tuple(waits))
            return states, words, final, (x, y, d), +g, time
        for i, z in enumerate(cells):
            g[z] += q + (i <= j)
        steps = q * 4 + j
        waits.append(steps)
        time += steps + 1
        d = (d - j + 1) % 4
        x = cells[j][0] + V[d][0]
        y = cells[j][1] + V[d][1]
        if x == y == d == 0:
            words.append(tuple(waits))
            waits = []
            if len(words) in [2 * k * j + 4 for j in [J, J + 1, J + 2, J + 3, k]]:
                states[(len(words) - 4) // (2 * k)] = (
                    time,
                    {z: c % n for z, c in (+g).items()},
                )
    raise AssertionError("cap")


def segment(k, start=None, stop=None):
    states, words, final, pose, g, time = actual(k)
    l = 0 if start is None else 2 * k * start + 4
    r = len(words) if stop is None else 2 * k * stop + 4
    groups = [(len(list(it)), packet) for packet, it in groupby(words[l:r])]
    return groups, final if stop is None else 0


def fit(v, w, z):
    return [v, w - v, z - v]


def candidate(fn):
    (a, x), (b, y), (c, z) = fn(0, 0), fn(1, 0), fn(0, 1)
    assert len(a) == len(b) == len(c), (len(a), len(b), len(c))
    groups = []
    for t, u, v in zip(a, b, c):
        assert len(t[1]) == len(u[1]) == len(v[1]), (len(groups), t, u, v)
        groups.append(
            [fit(t[0], u[0], v[0]), [fit(*delays) for delays in zip(t[1], u[1], v[1])]]
        )
    return dict(groups=groups, tail=fit(x, y, z))


def state(parity):
    def proof(u, v):
        j = J + parity + 2 * u
        return actual(j + v)[0][j][1]

    a, b, c = proof(0, 0), proof(1, 0), proof(0, 1)
    assert set(a) == set(b) == set(c)
    return [[*z, *fit(a[z], b[z], c[z])] for z in sorted(a)]


def build():
    doc = {"start": candidate(lambda u, v: segment(J + u, None, J))}
    for z in (0, 1):
        doc[f"anchor{z}"] = state(z)

        def step(u, v):
            j = J + z + 2 * u
            return segment(j + 1 + v, j, j + 1)

        doc[f"step{z}"] = candidate(step)
        doc[f"end{z}"] = candidate(
            lambda u, v: segment(J + z + 2 * u, J + z + 2 * u, None)
        )
    return doc


if __name__ == "__main__":
    q = build()
    Path(sys.argv[1]).write_text(json.dumps(q, separators=(",", ":")) + "\n")
    for k in range(J, J + 6):
        state, words, final, pose, grid, time = actual(k)
        print(
            k, (state[J][0], state[k][0]), len(words), len(grid) + 1, pose, time, final
        )
    for key, val in q.items():
        if isinstance(val, dict):
            print(key, len(val["groups"]), sum(len(g[1]) for g in val["groups"]))
