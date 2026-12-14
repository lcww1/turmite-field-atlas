"""Independent finite checks of the gap-three clocks, using literal rotated strings."""

import argparse
import collections
import csv
import io
from pathlib import Path

here = Path(__file__).resolve().parent


def clocks(n, p):
    assert n >= p + 12 and p in (1, 2)
    q, r = divmod(n - p - 12, 3)
    start = 8 * n + 80 + 72 * p
    end = start + (4 * n + 36) * q
    return start, q, r, end, end + 4 * n + 9 + 4 * r


def literal(n, p):
    a = "L" * (n - 4) + "RLLR"
    k = n - 1 - p
    return a[k:] + a[:k]


def check(n, p):
    w = literal(n, p)
    at = 4 * n + 32 * p
    other = literal(n + 1, p)
    h = (0, 0)
    d = 0
    counts = collections.Counter()
    cells = {h}
    moves = [(0, 1), (1, 0), (0, -1), (-1, 0)]
    start, q, r, end, stop = clocks(n, p) if n >= p + 12 else (0, 0, 0, 0, at)
    if n >= 32:
        assert stop - start >= n * n
    centre = {(x, y) for x in [-1, 0] for y in [-1, 0]}
    ring = {(x, y) for x in range(-2, 2) for y in range(-2, 2)} - centre
    for t in range(stop + 1):
        x, y = h
        c = counts[h]
        spin = w[c % n]
        if t < at:
            assert spin == other[c % (n + 1)]
        if t == at:
            assert (h, d, c, spin, other[c % (n + 1)]) == (
                (0, 0),
                0,
                n - 3 + p,
                "R",
                "L",
            )
        if start and t == start:
            assert len(cells) == 52 and (h, d) == ((0, 0), 0)
            base = set(cells)
            table = counts.copy()
            rights = []
        if start and t >= start:
            assert cells == base
            j, i = divmod(t - start, 4 * n + 36)
            if i == 0:
                assert (h, d) == ((0, 0), 0)
                for z in cells:
                    assert counts[z] == table[z] + j * (
                        n if z in centre else 3 if z in ring else 0
                    )
                if j > 0:
                    assert rights == [
                        17,
                        29,
                        30,
                        42,
                        4 * n + 8,
                        4 * n + 20,
                        4 * n + 23,
                        4 * n + 35,
                    ]
                rights = []
            if spin == "R":
                rights.append(i)
            if t == stop:
                assert (h, d, c, spin) == ((1, 0), 1, n - 3 + p, "R")
                assert rights == [17, 29, 30, 42, 4 * n + 8, 4 * n + 9 + 4 * r]
        counts[h] += 1
        d = (d + (-1 if spin == "L" else 1)) % 4
        a, b = moves[d]
        h = x + a, y + b
        cells.add(h)
    if start:
        assert (h, d) == ((1, -1), 2)


def results():
    s = io.StringIO()
    out = csv.writer(s, lineterminator="\n")
    out.writerow(
        [
            "n",
            "p",
            "K",
            "rule",
            "split_read",
            "plateau_start",
            "blocks",
            "remainder",
            "last_complete_block",
            "break_read",
            "checked_moves",
        ]
    )
    for n in list(range(8, 129)) + [256, 1000, 10**6]:
        for p in [1, 2]:
            physical = n <= 256
            if physical:
                check(n, p)
            cs = clocks(n, p) if n >= p + 12 else [""] * 5
            out.writerow(
                [
                    n,
                    p,
                    n - 1 - p,
                    literal(n, p) if n < 129 else "",
                    4 * n + 32 * p,
                    *cs,
                    ((cs[-1] or 4 * n + 32 * p) + 1) if physical else "",
                ]
            )
    return s.getvalue()


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Assertions required")
    parser = argparse.ArgumentParser()
    parser.add_argument("--write", action="store_true")
    a = parser.parse_args()
    f = here / "clocks.csv"
    text = results()
    if a.write:
        f.write_text(text)
    assert text.encode() == f.read_bytes()
    print("244 literal replays matched. Values beyond n=256 are formula evaluations.")
