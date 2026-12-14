"""Turn order, undirected edge drawing and endpoint bookkeeping."""

from collections import defaultdict
import csv
import gzip

csv.field_size_limit(2**25)
from pathlib import Path


def rows(p):
    p = Path(p)
    with gzip.open(p, "rt") if p.suffix == ".gz" else p.open() as f:
        return list(csv.DictReader(f))


def formatted(records):
    from io import StringIO

    f = StringIO()
    writer = csv.DictWriter(f, fieldnames=list(records[0]), lineterminator="\n")
    writer.writeheader()
    writer.writerows(records)
    return f.getvalue()


def save(p, records):
    text = formatted(records)
    p = Path(p)
    if p.suffix == ".gz":
        p.write_bytes(gzip.compress(text.encode(), mtime=0))
    else:
        p.write_text(text)


def draw(turns):
    """Canonical undirected geometry for comparison to a diagonal (2,2) strip.

    Encode a unit edge by its lower/left endpoint and its axis. Distinct
    points modulo (g,g) have keys (y-x, x mod g). A candidate must admit
    translation by (2,2), so enough to test periods 1 and 2. None means
    incompatible with our target family of drawings.
    """
    x = y = d = 0
    path = [(x, y)]
    for z in turns:
        d = (d + (1 if z == "R" else -1)) % 4
        x += (0, 1, 0, -1)[d]
        y += (1, 0, -1, 0)[d]
        path.append((x, y))
    assert d == 0 and (x or y)
    g = abs(x)
    if abs(y) != g:
        return None
    canonical = []
    for i in [0, 1]:
        for a, b in [(1, 1), (-1, 1), (1, -1), (-1, -1)]:
            pts = [(a * q[i], b * q[1 - i]) for q in path]
            if pts[-1][0] != pts[-1][1]:
                continue
            S = set()
            for p, q in zip(pts, pts[1:]):
                u, v = min(p, q)
                S.add((v - u, u % g, int(p[0] == q[0])))
            minimum = min(t[0] for t in S)
            for div in (1, 2):
                if g % div or any((v, (u + div) % g, k) not in S for v, u, k in S):
                    continue
                for j in range(div):
                    key = tuple(
                        sorted({(v - minimum, (u + j) % div, k) for v, u, k in S})
                    )
                    canonical.append((div, key))
                break
    return min(canonical) if canonical else None


def route(w, tr, target):
    actual = "".join(w[int(q["read"])] for q in tr)
    if len(actual) == len(target):
        for j in (0, 1):
            b = target if not j else target.translate(str.maketrans("LR", "RL"))
            phase = (b + b).find(actual)
            if phase >= 0:
                assert draw(actual) == draw(target)
                return "target", phase, j
    if draw(actual) == draw(target):
        return "drawing", "", ""
    return "other", "", ""


def verify_trace(q, tr, h):
    """Check all steps and self-intersections in the one-period trace."""
    p = int(q["period"])
    w = h["word"]
    seen = {}
    x0, y0, d0 = map(int, [tr[0]["x"], tr[0]["y"], tr[0]["incoming_heading"]])
    x, y, d = x0, y0, d0
    headings = []
    assert len(tr) == p and p > 0
    for j, t in enumerate(tr):
        assert list(
            map(int, [t[k] for k in ("phase", "x", "y", "incoming_heading")])
        ) == [j, x, y, d]
        c = int(t["read"])
        assert 0 <= c < len(w)
        if (x, y) in seen:
            assert c == (seen[x, y] + 1) % len(w)
        seen[x, y] = c
        headings.append(d)
        d = (d + (1 if w[c] == "R" else -1)) % 4
        x += (0, 1, 0, -1)[d]
        y += (1, 0, -1, 0)[d]
    assert (x - x0, y - y0, d) == (int(q["dx"]), int(q["dy"]), d0)
    assert x != x0 or y != y0
    assert (bytes(headings) * 2).find(bytes(headings), 1) == p


def verify_projection(w, target, z, colours):
    """Independent finite check of the edit distance to one prescribed route."""
    p = len(target)
    m = len(w)
    phase = int(z["phase"])
    swap = int(z["mirror"])
    h = int(z["heading"])
    signed = target if not swap else target.translate(str.maketrans("LR", "RL"))
    route = (signed * 2)[phase : phase + p]
    x = y = 0
    events = []
    for i, a in enumerate(route):
        events.append((x, y, i, a))
        h = (h + (1 if a == "R" else -1)) % 4
        x += (0, 1, 0, -1)[h]
        y += (1, 0, -1, 0)[h]
    assert (x, y, h) == (int(z["east"]), int(z["north"]), int(z["heading"]))
    assert abs(x) == abs(y) == 2
    byline = defaultdict(list)
    for u, v, i, a in events:
        k = u // x
        byline[u - x * k, v - y * k].append((k, i, a))
    if swap:
        assert colours == "blocked" and w[0] == "L" and int(z["edits"]) == -1
        assert all(
            min((-k, i, a) for k, i, a in group)[2] == "R" for group in byline.values()
        )
        assert w[int(z["read"])] != route[0]
        return
    vectors = colours.split(".")
    assert len(vectors) == len(byline) + 1 and not vectors[-1]
    nonzero = bad = zero = bulk = 0
    next_fail = []
    read = change = -1
    for key, line in zip(sorted(byline), vectors[:-1]):
        dep = byline[key]
        assert not line.endswith("0")
        low = min(k for k, _, _ in dep)
        high = max(k for k, _, _ in dep)
        values = [int(a, 36) for a in line]
        assert all(0 <= c < m for c in values)
        # Beyond the last nonzero and the last change in support,
        # the same full chronological turns always begin with colour zero.
        for level in range(low, max(high + 1, low + len(values)) + 1):
            c = values[level - low] if level - low < len(values) else 0
            nonzero += bool(c)
            todo = sorted(((level - k) * p + i + 1, a) for k, i, a in dep if k <= level)
            required = "".join(a for _, a in todo)
            source = w * (2 + len(required) // m)
            miss = next(
                (j for j, (_, a) in enumerate(todo) if source[c + j] != a), None
            )
            if miss is None:
                continue
            assert c or level < high
            bad += 1
            zero += c == 0
            bulk += level >= high
            replacement = source.find(required)
            assert 0 <= replacement < m
            first = todo[miss][0]
            if first == 1:
                assert read < 0
                read, change = c, replacement
            else:
                next_fail.append(first)
    assert [nonzero, bad, zero, bulk, read, change, min(next_fail, default=0)] == [
        int(z[k])
        for k in [
            "nonzero",
            "edits",
            "zero_edits",
            "bulk_edits",
            "read",
            "first_edit",
            "next_failure",
        ]
    ]
    assert (bad == 0) == (z["kind"] == "entrance")
