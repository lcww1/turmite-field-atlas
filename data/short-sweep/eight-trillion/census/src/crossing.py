"""First-passage observations, direct geometric tests and transfer clocks."""

import csv, gzip, io
from pathlib import Path
from dataclasses import dataclass

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
DERIVED = ROOT / "derived"
FIT = 10**10
END = 10**11
D = ((0, 1), (1, 0), (0, -1), (-1, 0))


def read(f):
    with Path(f).open() as stream:
        return list(csv.DictReader(stream))


def save(path, rows, check=False):
    assert rows, path
    s = io.StringIO()
    w = csv.DictWriter(s, fieldnames=list(rows[0]), lineterminator="\n")
    w.writeheader()
    w.writerows(rows)
    if check:
        assert Path(path).read_text() == s.getvalue(), path
    else:
        Path(path).write_text(s.getvalue())


def roster():
    cases = read(DATA / "crossing-candidates.csv")
    return {
        **{r["rule"]: r["family"] for r in cases},
        "LRRRRLLLLL": "positive",
        "LRRLLRR": "isolated",
    }


def mirror(w):
    return w.translate(str.maketrans("LR", "RL"))


def numeric(s):
    return tuple(map(int, s.split()))


def contents(folder, w, ext):
    f = Path(folder) / (w + "." + ext)
    if f.exists():
        return f.read_text().splitlines()
    return gzip.decompress(Path(str(f) + ".gz").read_bytes()).decode().splitlines()


@dataclass
class Event:
    s: int
    t: int
    x: int
    y: int
    h: int
    l: int
    r: int
    b: int
    u: int
    area: int
    trace: str = ""
    pre2: tuple = ()
    deltas: tuple = ()
    projected: str = ""
    changes: tuple = ()


def events(folder, w, horizon):
    old = horizon == FIT
    raw = contents(folder, w, "events" if old else "csv")
    rows = {}
    for a in csv.reader(raw if old else raw[1:]):
        e = Event(*map(int, a[:10]))
        assert e.s == len(rows) + 2 and e.s == 1 + max(e.r - e.l, e.u - e.b)
        if e.s > 2:
            before = rows[e.s - 1]
            assert before.t < e.t <= horizon and before.area < e.area
            assert (
                before.l >= e.l
                and before.r <= e.r
                and before.b >= e.b
                and before.u <= e.u
            )
        assert e.x in (e.l, e.r) or e.y in (e.u, e.b)
        assert (e.x + e.y - e.t) % 2 == 0 and (e.h - e.t) % 2 == 0
        if e.s >= 21 and e.s % 2:
            if old:
                e.trace = a[10]
                e.pre2 = tuple(map(int, a[11:13]))
            else:
                e.pre2 = tuple(map(int, a[10:12]))
                e.trace = a[12]
                e.deltas = numeric(a[13])
                e.projected = a[14]
                e.changes = numeric(a[15])
            assert len(e.trace) == min(8 * e.s + 64, horizon - e.t)
        rows[e.s] = e
    if old:
        ledger = {
            int(row[0]): tuple(map(int, row[1:]))
            for row in csv.reader(contents(folder, w, "ledger"))
        }
        state = {}
        for row in csv.reader(contents(folder, w, "checks")):
            t, s, x, y, h, area, width, height = map(int, row)
            assert s == max(width, height)
            state[t] = (area, width, height, x, y, h)
    else:
        ledger = {}
        state = {}
        for row in contents(folder, w, "samples"):
            t, area, width, height, x, y, h, l, r, b, u = numeric(row)
            assert width == r - l + 1 and height == u - b + 1
            state[t] = (area, width, height, x, y, h)
    assert set(state) == {10**k for k in range(6, 11 + int(not old))}
    assert max(rows) == max(state[horizon][1:3])
    for t, (_, width, height, *_) in state.items():
        s = max(width, height)
        assert rows[s].t <= t and (s + 1 not in rows or rows[s + 1].t > t)
    return rows, ledger, state


def chart(e, d, p):
    n = e.s // 2
    dx = p[0] - e.x
    dy = p[1] - e.y
    ex, ey = D[(e.h + 1) % 4]
    nx, ny = D[e.h]
    return (n - 2 * d + dx * ex + dy * ey, n + dx * nx + dy * ny)


def pose(e):
    return e.x, e.y


def geometry(rows, s, d):
    e = rows[s]
    n = s // 2
    prev = rows[s - 1]
    prev2 = rows[s - 2]
    corners = [chart(e, d, (x, y)) for x in (e.l, e.r) for y in (e.b, e.u)]
    span = (
        min(y for x, y in corners) == -n
        and max(y for x, y in corners) == n
        and min(x for x, y in corners) >= -n - 1
        and max(x for x, y in corners) <= n - 1
    )
    even = chart(e, d, pose(prev)) == (-n, -n) and (prev.h - e.h) % 4 == 2
    penultimate = chart(e, d, e.pre2) == (n - 2 * d - 1, n - 1)
    shift = chart(e, d, pose(prev2)) == (n - 2 * d - 1, n - 1) and prev2.h == e.h
    landing = (
        s + 1 in rows
        and chart(e, d, pose(rows[s + 1])) == (-n - 1, -n - 1)
        and (rows[s + 1].h - e.h) % 4 == 2
    )
    return tuple(map(int, (span, even, penultimate, shift, landing)))


def strip(s, d):
    n = s // 2
    a = n - 2 * d
    assert 1 <= d < n
    fields = {(x, n): 0 for x in range(-n - 1, a + 1)}
    fields.update({(x, n - 1): 2 if x == a - 1 else 1 for x in range(-n, a)})
    fields.update({(-n - 1, y): 0 for y in range(-n, n)})
    fields.update({(-n, y): 1 for y in range(-n, n - 1)})
    assert len(fields) == 4 * s - 4 * d - 3
    return fields


def target(s, d):
    n = s // 2
    a, b = n - d, n - 1
    assert 1 <= d < n
    return "LLRR" * a + "LLLR" + "RLLR" * b + "RL", "0021" + "0011" * (
        a - 1
    ) + "0002" + "1001" * b + "10"


def follow(w, rows, s):
    e = rows[s]
    x, y, h = e.x, e.y, e.h
    l, r, b, u = e.l, e.r, e.b, e.u
    first = {}
    now = {}
    turns = ""
    gap = None
    for j, ch in enumerate(e.trace):
        c = int(ch, 16)
        assert c < len(w) and now.get((x, y), c) == c
        if gap is None:
            first.setdefault((x, y), c)
        now[x, y] = (c + 1) % len(w)
        turns += w[c]
        h = (h + (1 if w[c] == "R" else -1)) % 4
        dx, dy = D[h]
        x += dx
        y += dy
        if gap is None:
            l = min(l, x)
            r = max(r, x)
            b = min(b, y)
            u = max(u, y)
            if 1 + max(r - l, u - b) > s:
                gap = j + 1
                v = rows[s + 1]
                assert (v.t - e.t, v.x, v.y, v.h, v.l, v.r, v.b, v.u) == (
                    gap,
                    x,
                    y,
                    h,
                    l,
                    r,
                    b,
                    u,
                ), (w, s, "arrival")
    actual = rows[s + 1].t - e.t if s + 1 in rows else None
    assert gap == (actual if actual and actual <= len(e.trace) else None)
    return turns, first, actual


def inspect(w, rows, s, ledger=None):
    e = rows[s]
    n = s // 2
    turns, first, gap = follow(w, rows, s)
    short = bool(gap and gap <= len(e.trace))
    if ledger is not None:
        assert (s in ledger) == short
        counts = ledger.get(s, ("",) * 6)
    else:
        assert len(e.deltas) == len(first) and all(a >= 0 for a in e.deltas)
        counts = (
            (
                len(first),
                sum(z % len(w) != 0 for z in e.deltas),
                sum(z > 0 for z in e.deltas),
                sum(e.deltas),
                int(pose(rows[s - 1]) in first),
                int(e.pre2 in first),
            )
            if short
            else ("",) * 6
        )
    d = (4 * s - gap - 2) // 4 if gap else -1
    valid = bool(short and 1 <= d < n and gap == 4 * s - 4 * d - 2)
    route = raw = ready = two = joint = 0
    span = anchor = second = shift = land = ""
    if valid:
        span, anchor, second, shift, land = geometry(rows, s, d)
        tt, cc = target(s, d)
        route = int(turns[:gap] == tt)
        raw = int(e.trace[:gap] == cc)
        ready = int({chart(e, d, p): c for p, c in first.items()} == strip(s, d))
        two = int(
            counts[1:] == (2, 2, 2, 1, 1)
            and e.pre2 != pose(rows[s - 1])
            and e.t - rows[s - 1].t > 2
        )
        joint = int(all((span, anchor, second, land, route, raw, ready, two)))
    return dict(
        rule=w,
        side=s,
        even=rows[s - 1].t,
        start=e.t,
        wait=e.t - rows[s - 1].t,
        gap=gap or "",
        inset=d if valid else "",
        turns=route,
        raw=raw,
        span=span,
        corner=anchor,
        penultimate=second,
        shift=shift,
        landing=land,
        ready=ready,
        unique=counts[0],
        changed=counts[1],
        touched=counts[2],
        writes=counts[3],
        touch_first=counts[4],
        touch_last=counts[5],
        two_write=two,
        joint=joint,
        linked=0,
        streak=joint,
    )


def classify(w, rows, ledger=None):
    allrows = []
    for s in range(21, max(rows) + 1, 2):
        q = inspect(w, rows, s, ledger)
        if (
            q["joint"]
            and q["shift"]
            and allrows
            and allrows[-1]["joint"]
            and q["inset"] == allrows[-1]["inset"]
        ):
            q["linked"] = 1
            q["streak"] = allrows[-1]["streak"] + 1
        allrows.append(q)
    return allrows


def training(folder):
    assigned = []
    landing = []
    expected = {r["atlas"]: r for r in read(DATA / "controls_rules.csv")}
    states = {(r["word"], int(r["t"])): r for r in read(DATA / "previous_samples.csv")}
    for w, family in roster().items():
        rows, ledger, state = events(folder, w, FIT)
        if w not in expected:
            for t, values in state.items():
                q = states[w, t]
                assert values == tuple(
                    int(q[k]) for k in ("area", "width", "height", "x", "y", "heading")
                ), (w, t, "old check")
        pairs = classify(w, rows, ledger)
        landing.extend(pairs)
        matched = [q for q in pairs if q["joint"]]
        last = matched[-1] if matched else {}
        longest = max([q["streak"] for q in pairs] + [0])
        if w in expected:
            v = expected[w]
            assert len(matched) == int(v["family_two_writes"]) and longest == int(
                v["family_longest_streak"]
            ), (w, len(matched), longest)
        assigned.append(
            dict(
                rule=w,
                tim=mirror(w),
                family=family,
                control=int(w in expected),
                side10=max(rows),
                arrivals=len(pairs),
                complete=sum(bool(p["gap"]) for p in pairs),
                matches=len(matched),
                links=sum(p["linked"] for p in pairs),
                longest=longest,
                last_side=last.get("side", ""),
                last_streak=last.get("streak", ""),
                inset=last.get("inset", ""),
            )
        )
    return assigned, landing
