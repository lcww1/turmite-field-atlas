"""Verify declarations against exports and compare with a fresh literal replay.

Work from the final evidence directory (or a completed build).
"""

from pathlib import Path
import csv
from events import clock, block

if not __debug__:
    raise RuntimeError("Run with assertions enabled")


def records(path):
    with open(path) as f:
        return list(csv.DictReader(f))


def read_queries():
    src = Path("Snapshots.lean").read_text()
    rows = records("queries.csv")
    queries = {}
    log = Path("Snapshots.log").read_text()
    for j, row in enumerate(rows):
        t, a, x, y, d, l, r, b, u, n, m, p, copy, offset, cost = map(int, row.values())
        assert t not in queries and block(t) == n
        name = f"theorem sample{j} : Query {t} {a} ({x}) ({y}) {d} ({l}) ({r}) ({b}) ({u}) where"
        assert src.count(name) == 1
        assert f"'StripMotion.Triangle.sample{j}' depends on axioms" in log
        queries[t] = a, x, y, d, l, r, b, u
    print(f"{len(queries)} exported queries match the Lean statements and audits")
    old = records("history.csv")
    assert len(old) == 20
    for row in old:
        assert row["rule"] == "LLRLRRLLL"
        t = int(row["t"])
        assert (
            tuple(int(row[k]) for k in ["area", "x", "y", "d", "l", "r", "b", "u"])
            == queries[t]
        )
        a, x, y, d, l, r, b, u = queries[t]
        assert (r - l + 1, u - b + 1) == (int(row["width"]), int(row["height"]))
    print(f"{len(old)} previous physical samples agree on area, head, heading and box")
    return queries


def validate_edges():
    rows = records("events.csv")
    assert (
        len(rows) == 18
        and "'StripMotion.Triangle.rectangleLaw'" in Path("RecordLaw.log").read_text()
    )
    last = (0, 0)
    for j, row in enumerate(rows):
        assert (
            int(row["marker"]) == j
            and row["next_record"] == ["north", "south", "east"][j % 3]
        )
        assert int(row["column"]) == j // 3
        a, b = int(row["starts_at"]), int(row["extra_start"])
        c, d = int(row["ends_at"]), int(row["extra_end"])
        assert c > a and d >= b
        assert (a, b) == last
        last = c, d
    assert last == (19344, 480)
    return rows


def box(row, n):
    return (
        -43,
        int(row["base_right"]) + 6 * n,
        int(row["base_bottom"]) - 6 * n,
        int(row["base_top"]) + 6 * n,
    )


def forward(rows):
    """Independent coordinate dictionary including arrival at the final head."""
    certificates = {}
    starts = set()
    for n in range(4, 15):
        starts.add(clock(n))
        for r in rows:
            start = clock(n) + int(r["starts_at"]) + int(r["extra_start"]) * n
            end = clock(n) + int(r["ends_at"]) + int(r["extra_end"]) * n
            gain = (
                int(r["start_departed"])
                + 2991 * n
                + 36 * n * n
                + int(r["extra_departed"]) * n
            )
            for i in range(start, end):
                certificates[i] = (box(r, n), gain if i == start else None)
    x = y = l = r = b = u = 0
    heading = 1
    counts = {}
    for t in range(clock(15)):
        l = min(l, x)
        r = max(r, x)
        b = min(b, y)
        u = max(u, y)
        old = counts.get((x, y), 0)
        if t in certificates:
            rect, g = certificates[t]
            assert rect == (l, r, b, u)
            if g is not None:
                assert len(counts) == g
        if t in starts:
            n = block(t)
            assert (x, y, heading) == (238 + 6 * n, -239 - 6 * n, 0)
            assert old == 0 and len(counts) == 66721 + 2991 * n + 36 * n * n
        counts[x, y] = old + 1
        heading = (heading + (-1 if old % 9 in (2, 4, 5) else 1)) % 4
        x += (1, 0, -1, 0)[heading]
        y += (0, 1, 0, -1)[heading]
    print(
        f"Independent literal replay to move {clock(15) - 1} confirms {len(certificates)} exact boxes and 198 first-departure counts"
    )


if __name__ == "__main__":
    rows = validate_edges()
    for t, reading in read_queries().items():
        n = block(t)
        row = next(
            q
            for q in rows
            if t < clock(n) + int(q["ends_at"]) + int(q["extra_end"]) * n
        )
        assert reading[-4:] == box(row, n)
    forward(rows)
