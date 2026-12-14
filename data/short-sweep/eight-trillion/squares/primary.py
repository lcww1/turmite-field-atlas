"""Primary blank test and exact phase-resolved queries for LRLLLLLLLLLLLLRL."""

import csv, gzip, sys
from math import isqrt
from collections import Counter
from replay import WORD, VECTORS, changes, initial
from certify import cyclic, Block
from catalogue import data, put
from stretch import images, Stretch

if not __debug__:
    raise RuntimeError("assertions required")
T = 124255940
A = 3884
D = 2012
G = 516
pose = (T, A, -28, 32, 0, -32, 31, -31, 32)
cuts = (-1, -6, -1, 19)


def clock(k):
    return T + D * k + 64 * k * (k - 1)


def area(k):
    return A + G * k + 16 * k * (k - 1)


def north(h):
    p = h % 2
    return (
        16 * h * h - 50 * h + 124241156 - 8 * p,
        4 * h * h - 6 * h - 20 - 6 * p,
        4 - h + 2 * p,
        h,
        0,
        -h,
        h - 1,
        1 - h,
        h,
    )


def fixture():
    start = {
        (x, y): v
        for x, y, v in (
            tuple(map(int, row))
            for row in csv.reader(
                gzip.decompress((data / "primary-start.gz").read_bytes())
                .decode()
                .splitlines()
            )
        )
    }
    assert (
        WORD == cyclic(16, 2)
        and len(WORD) == 16
        and [i for i, c in enumerate(WORD) if c == "R"] == [1, 14]
    )
    m = Block(WORD, start, pose, 4)
    assert m.verify(cuts)
    assert (m.D, m.G, m.touched, len(m.sites), len(m.checks), len(m.support)) == (
        D,
        G,
        886,
        1110,
        1178,
        369,
    )
    assert m.level == Counter({0: 516, 1: 506, 2: 496, 3: 484, 4: 10})
    assert all(old == new for z, q, old, new in m.checks)
    assert set(m.support) <= {r[:2] for r in m.trace[:-1]}
    assert sum(m.roles[i] in (0, 1) for i in range(D)) == 64
    assert sum(m.roles[i] in (2, 3) for i in range(D)) == 64
    marks = [len(images(m, z, 1, 0)) for z in m.support]
    assert sum(marks) - len(marks) == 12
    assert sum(len(images(m, z, 0, 1)) - 1 for z in m.support) == 12
    assert max(m.support.values()) == 3
    assert m.events[3] == (982, -27, 33, 0, A + 248)
    assert sum(m.fresh[i] for i in range(982) if m.roles[i] >= 0) == 16
    assert sum(1 for i in range(982) if m.roles[i] >= 0) == 64
    return m


def query(m, t):
    assert t >= T
    k = (isqrt((D - 64) ** 2 + 256 * (t - T)) - (D - 64)) // 128
    assert clock(k) <= t < clock(k + 1)
    rem = t - clock(k)
    total = area(k)
    for i, j, s in m.parts:
        length = j - i
        copies = 1 if s < 0 else k + 1
        gain = sum(m.fresh[i:j])
        if rem >= length * copies:
            rem -= length * copies
            total += gain * copies
            continue
        which, partial = divmod(rem, length)
        u = i + partial
        x, y, d, v = m.trace[u]
        cx, cy = m.locate(x, y)
        dx = (
            (-2 * k + 4 * which) * (1 if s == 0 else -1)
            if s in (0, 1)
            else (-2 * k if x < cx else 2 * k)
        )
        dy = (
            (-2 * k + 4 * which) * (1 if s == 3 else -1)
            if s in (2, 3)
            else (-2 * k if y < cy else 2 * k)
        )
        total += which * gain + sum(m.fresh[i : u + 1])
        l, r, b, h = m.box[u]
        return (
            t,
            total,
            x + dx,
            y + dy,
            d,
            l - 2 * k,
            r + 2 * k,
            b - 2 * k,
            h + 2 * k,
            v,
        )
    raise AssertionError("phase overflow")


def compare(m):
    samples = changes(data / "primary-samples.csv")
    events = changes(data / "primary-extents.csv")
    assert len(events) == 4094
    assert events[-1][:9] == north(1024)
    assert events[-1][9:11] == (10412132, 124245760)
    assert next(r for r in events if r[8] == 29 and r[4] == 0)[:2] == (124253146, 3160)
    assert north(29)[:2] == (124253154, 3164)
    seen = 0
    ns = 0
    for r in events:
        if r[4] == 0 and r[8] >= 30:
            ns += 1
            assert r[:9] == north(r[8])
        if r[0] >= T:
            assert query(m, r[0])[:9] == r[:9]
            assert r[9:11] == (10412132, 124245760)
            seen += 1
    assert ns == 995 and seen == 3969, (ns, seen)
    for r in samples:
        if r[0] >= T:
            assert query(m, r[0])[:9] == r[:9]
    assert next(r for r in samples if r[0] == 10000000)[:5] == (10000000, 966, 0, 2, 0)
    assert next(r for r in samples if r[0] == 100000000)[:5] == (
        100000000,
        1276,
        -2,
        -2,
        2,
    )
    print(
        "Primary controls",
        seen,
        "derived extent states and",
        ns,
        "north arrivals through y=1024.",
    )
    for h in [32, 33, 34, 127, 128, 129, 1001, 100000000, 1000000000000]:
        q = north(h)
        assert query(m, q[0])[:9] == q
    # A later shifted-cut control from the same independent run is replayed separately.
    assert query(m, 124496900)[:5] == (124496900, 64748, -124, 128, 0)
    # Re-check the earlier candidate cuts by replaying the short path into the actual entrance.
    old = initial(data / "before.csv")
    times = {r[8]: r for r in events if r[4] == 0}
    t, _, x, y, d = times[30][:5]
    for h, proposed in ((30, (1, -8, 1, -1)), (31, (-2, -5, 0, 0))):
        f = Block(WORD, old, times[h], 4)
        assert not f.verify(proposed) and len(f.failures) == 8
        while t < times[h + 1][0]:
            v = old.get((x, y), 0)
            d = (d + (1 if WORD[v % 16] == "R" else -1)) % 4
            old[x, y] = v + 1
            x += VECTORS[d][0]
            y += VECTORS[d][1]
            t += 1
    assert t == T and (x, y, d) == m.head and old == m.start
    assert not m.verify((-1, 4, -1, 1)) and len(m.failures) == 16
    print(
        "Two earlier challenges have eight failures each. Near-center cuts at h=32 have",
        len(m.failures),
    )
    assert m.verify(cuts)
    # Falsify the visited-flag component without changing a single colour.
    damaged = sum(
        old != (new[0], False if q == m.trace[-1][:2] else new[1])
        for z, q, old, new in m.checks
    )
    assert damaged == 1
    for a in [0, 1, 7, 27]:
        s = Stretch(m, "LRLL", a, 0)
        assert len(s.seed["cells"]) == 369 + 12 * a
        records, _ = s.stepwise(5)
        for row in records:
            k = row[3]
            assert row[5] == 1 + 369 + 12 * a + (516 + 16 * a) * k + 16 * k * (k - 1)
            assert row[6] - row[7] == 4 * a
            assert row[9:12] == (232 + 8 * a + 10 * k, 253 + 8 * a + 12 * k, 10 * k - 6)
    # Independent observed raw-colour histogram and peak.
    assert max(m.start.values()) == 10412538
    assert m.start[(0, 0)] == 10412133


def tables(m, target):
    def label(i):
        if i == m.D:
            return "terminal"
        if m.roles[i] >= 0:
            return ("upper", "lower", "east", "west")[m.roles[i]]
        x, y = m.trace[i][:2]
        a, b = m.locate(x, y)
        return ("N" if y >= b + 4 else "S") + ("E" if x >= a + 4 else "W")

    put(
        target,
        "primary-lap.csv",
        "elapsed x y d raw discovered section",
        ((i, *z, m.fresh[i], label(i)) for i, z in enumerate(m.trace)),
    )
    put(
        target,
        "primary-sites.csv",
        "x y prior_raw prior_visited post_raw post_visited",
        (
            (
                x,
                y,
                m.start.get((x, y), 0),
                int((x, y) in m.initial),
                m.post.get((x, y), 0),
                int((x, y) in m.visited),
            )
            for x, y in sorted(m.sites)
        ),
    )
    put(
        target,
        "primary-checks.csv",
        "x y next_x next_y outside raw visited",
        (
            (*z, *q, int(not m.inside(q)), raw, int(flag))
            for z, q, (raw, flag), _in_post in m.checks
        ),
    )
    put(
        target,
        "primary-parts.csv",
        "first limit role x y d end_x end_y end_d moves discoveries",
        (
            (
                i,
                j,
                label(i),
                *m.trace[i][:3],
                *m.trace[j][:3],
                j - i,
                sum(m.fresh[i:j]) + int(j == m.D) * m.fresh[m.D],
            )
            for i, j, s in m.parts
        ),
    )
    clocks = [
        T,
        clock(1),
        124496900,
        134217728,
        140967172,
        10**9,
        10**10,
        10**11,
        10**12,
        2 * 10**12,
        8 * 10**12,
    ]
    put(
        target,
        "queries.csv",
        "t A x y d west east south north raw",
        (query(m, t) for t in clocks),
    )


if __name__ == "__main__":
    m = fixture()
    if len(sys.argv) > 1:
        print("t,A,x,y,d,west,east,south,north,raw")
        for t in sys.argv[1:]:
            print(*query(m, int(t)), sep=",")
    else:
        compare(m)
