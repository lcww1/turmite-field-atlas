"""Turn order, undirected edge drawing and endpoint bookkeeping."""

from collections import Counter
import csv
import gzip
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


def summaries(roster, panel, samples, traces):
    byid = {q["number"]: q for q in panel}
    records = []
    for h in roster:
        n = h["number"]
        path = samples[n]
        q = path[-1]
        cut = int(h["limit"])
        actual = int(q["clock"])
        assert actual <= cut
        tr = traces.get(n)
        names = ("period", "dx", "dy", "path", "pose", "full")
        kind, phase, mirror = "finite", "", ""
        if q["stop"] == "highway":
            assert 0 <= int(q["path"]) <= int(q["pose"]) <= int(q["full"]) <= actual
            verify_trace(q, tr, h)
            kind, phase, mirror = route(h["word"], tr, h["turns"])
        elif q["stop"] == "resource":
            kind = "resource"
        else:
            assert q["stop"] == "budget" and actual == cut and not tr

        def label(clock):
            if clock > cut:
                return ""
            if q["stop"] == "highway" and int(q["path"]) <= clock:
                return kind
            if actual < clock and q["stop"] == "resource":
                return "resource"
            assert clock in {int(r["clock"]) for r in path}
            return "finite"

        base = byid.get(n, {})
        rec = dict(
            word=h["word"],
            number=n,
            origin=h["origin"],
            panel=h["panel"],
            source_number=base.get("source_number", ""),
            flip_position=base.get("flip_position", ""),
            pair=h["pair"],
            arm=h["arm"],
            status_1e9=label(10**9),
            status_1e10=label(10**10),
            stop=q["stop"],
            clock=actual,
            area_at_stop=q["area"],
            best_failed_run=q["match"],
            **{k: q[k] if tr else "" for k in names},
            target_phase=phase,
            turn_mirror=mirror,
        )
        records.append(rec)
    return records


def parents(records):
    out = []
    for q in records:
        if q["panel"] != "positive":
            continue
        group = [
            g
            for g in records
            if g["panel"] == "suffix_flip" and g["source_number"] == q["number"]
        ]
        z = dict(
            source_number=q["number"],
            origin=q["origin"],
            word=q["word"],
            path=q["path"],
            variants=len(group),
        )
        for k in ("1e9", "1e10"):
            c = Counter(g["status_" + k] for g in group)
            z.update(
                {
                    s + "_" + k: c[s]
                    for s in ("target", "drawing", "other", "finite", "resource")
                }
            )
        z["target_variants"] = " ".join(
            g["number"] for g in group if g["status_1e10"] == "target"
        )
        out.append(z)
    return out


def pair_table(records):
    index = {(int(a["pair"]), a["arm"]): a for a in records if a["arm"]}
    assert len(index) == 256
    out = []
    for j in range(128):
        l, r = index[j, "L"], index[j, "R"]
        assert l["word"][:20] == r["word"][:20] and l["word"][21:] == r["word"][21:]
        assert l["word"][20] + r["word"][20] == "LR"
        out.append(
            dict(
                pair=j,
                tail=l["word"][21:],
                left=l["number"],
                right=r["number"],
                L_status=l["status_1e9"],
                R_status=r["status_1e9"],
            )
        )
    return out
