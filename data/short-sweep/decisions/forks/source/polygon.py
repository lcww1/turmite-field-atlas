"""Check a piecewise translation certificate. All arithmetic for the proof is integer."""

import json, sys, math, itertools, collections
from pathlib import Path
from fractions import Fraction as F

D = [(0, 1), (1, 0), (0, -1), (-1, 0)]


def dot(a, p):
    return a[0] * p[0] + a[1] * p[1]


def combo(a, k, b, j):
    return (a[0] * k + b[0] * j, a[1] * k + b[1] * j)


def det(a, b):
    return a[0] * b[1] - a[1] * b[0]


def neg(p):
    return -p[0], -p[1]


def rot(p):
    return -p[1], p[0]


def primitive(a):
    g = math.gcd(*a)
    return (a[0] // g, a[1] // g)


def lohi(g, points):
    v = [dot(g, p) for p in points]
    return min(v), max(v)


class Form:
    def __init__(self, r, s, points):
        self.fixed = s is None
        if self.fixed:
            s = rot(r)
        self.r, self.s = r, s
        z = det(r, s)
        assert z != 0, (r, s)
        u, v = neg(rot(s)), rot(r)
        if z < 0:
            u, v, z = neg(u), neg(v), -z
        self.den = z
        self.gates = []
        for i, a in enumerate((u, v)):
            m, M = lohi(a, points)
            bias = z if (not self.fixed and i == 0) else 0
            self.gates.append((a, m + bias, M + bias))
        if self.fixed:
            m, M = lohi(neg(v), points)
            self.gates.append((neg(v), m, M))
        self.tau = u if self.fixed else combo(u, 1, v, 1)
        self.lo, self.hi = lohi(self.tau, points)
        self.classes = len({(dot(u, p) % z, dot(v, p) % z) for p in points})

    def last(self, T):
        return (sum(map(abs, self.tau)) * T - self.lo) // self.den


def prepare(ex):
    w = ex["word"]
    t, x, y, h = ex["first"]
    rows = ex["rows"]
    r = tuple(ex["delta"])
    x0, y0, h0 = x, y, h
    assert (
        0 <= t < 10**9
        and set(w) == {"L", "R"}
        and ex["north_in_frame"] in range(4)
        and 1 < len(w) <= 21
    )
    assert r != (0, 0)
    groups = collections.defaultdict(list)
    fixed = added = 0
    blocks = []
    for row in rows:
        assert len(row) % 2 == 1
        for k, s in enumerate(row):
            p = x, y, h
            steps = []
            for digit in s:
                a = int(digit, 21)
                assert a < len(w)
                steps.append((x, y, a))
                h = (h + (1 if w[a] == "R" else -1)) % 4
                x += D[h][0]
                y += D[h][1]
            if k % 2:
                added += len(s)
                assert h == p[2]
                target = r[0] + x - p[0], r[1] + y - p[1]
                assert det(r, target) != 0, (r, target)
                x, y, h = p
            else:
                fixed += len(s)
                target = None
            if steps:
                groups[r, target].extend((i, j) for i, j, a in steps)
                blocks.append((r, target, steps))
            if target is not None:
                r = target
    assert added and r == tuple(ex["delta"]) and (x - x0, y - y0, h) == (*r, h0)
    return [Form(r, s, p) for (r, s), p in groups.items()], blocks, fixed, added


def certifies(forms, e, f, l, u, d, T, v):
    # u0 = e + b*f for b in [l/d,u/d]. Check both zz=rho*u0 and zz-v.
    ev, fv = dot(e, v), dot(f, v)
    if not (0 < ev < T and (l + d) * T >= d * fv and (d - u) * T >= -d * fv):
        return False
    p = combo(e, d, f, l)
    q = combo(e, d, f, u)

    def below(a, c):
        return max(dot(a, p), dot(a, q)) * T < min(0, c) * d

    def above(a, c):
        return min(dot(a, p), dot(a, q)) * T > max(0, c) * d

    active = []
    for g in forms:
        if any(below(a, m + min(0, dot(a, v))) for a, m, M in g.gates):
            continue
        for a, m, M in g.gates:
            av = dot(a, v)
            if av % g.den:
                return False
            if av != 0 and not above(a, M + max(0, av)):
                return False
        for j in active:
            gap = combo(g.tau, j.den, j.tau, -g.den)
            av = dot(gap, v)
            if av == 0:
                continue
            mn = g.lo * j.den - j.hi * g.den + min(av, 0)
            mx = g.hi * j.den - j.lo * g.den + max(av, 0)
            if not (below(gap, mn) or above(gap, mx)):
                return False
        active.append(g)
    return True


def candidates(forms):
    rays = {(1, 0), (0, 1), (1, 1), (1, -1)}
    for g in forms:
        rays.add(primitive(g.r))
        if not g.fixed:
            rays.add(primitive(g.s))
        for j in forms:
            gap = combo(g.tau, j.den, j.tau, -g.den)
            if gap != (0, 0):
                rays.add(primitive(rot(gap)))
    out = set()
    for a in rays:
        for r in (a, neg(a)):
            den = {1}
            for g in forms:
                t = math.lcm(*(g.den // math.gcd(g.den, dot(r, v[0])) for v in g.gates))
                if t <= 300:
                    den |= {math.lcm(t, i) for i in den if math.lcm(t, i) <= 300}
            out.update(
                (k * r[0], k * r[1])
                for k in den
                if max(abs(k * r[0]), abs(k * r[1])) <= 2200
            )
    return sorted(out, key=lambda p: (sum(map(abs, p)), p))


def search(forms, T, options):
    chosen = []
    d = 256
    for side, e in enumerate(D):
        f = rot(e)
        prior = []
        possible = [v for v in options if dot(v, e) > 0 and dot(v, e) >= abs(dot(v, f))]

        def cover(l, u):
            if u <= l:
                return True
            for v in itertools.chain(prior, possible):
                if certifies(forms, e, f, l, u, d, T, v):
                    chosen.append([side, l, u, *v])
                    if v not in prior:
                        prior.append(v)
                    return True
            if u - l == 1:
                return False
            mid = (l + u) // 2
            return cover(l, mid) and cover(mid, u)

        if not cover(-d, d):
            return
    return chosen


def check_cover(forms, T, zones):
    i, left = 0, -256
    for side, l, u, x, y in zones:
        assert all(type(i) is int for i in (side, l, u, x, y))
        assert i == side and l == left and l < u <= 256
        assert certifies(forms, D[i], rot(D[i]), l, u, 256, T, (x, y))
        left = u
        if u == 256:
            i += 1
            left = -256
    assert i == 4


def plan(name):
    ex = json.loads(Path(name).read_text())
    g, b, F0, F1 = prepare(ex)
    m = max(max(abs(i), abs(j)) for _, _, pts in b for i, j, a in pts)
    options = candidates(g)
    M = 0
    x = y = 0
    h = ex["north_in_frame"]
    w = ex["word"]
    board = {}
    for clock in range(ex["first"][0]):
        a = board.get((x, y), 0)
        board[x, y] = (a + 1) % len(w)
        M = max(M, abs(x), abs(y))
        h = (h + (1 if (ex["original"] if clock < ex["edit"] else w)[a] == "R" else -1)) % 4
        x += D[h][0]
        y += D[h][1]
    assert (x, y, h) == tuple(ex["first"][1:])
    for k in [3, 6, 10, 16, 24, 36, 50, 80, 120]:
        T = max(m, M, 20) * k
        zones = search(g, T, options)
        if zones:
            check_cover(g, T, zones)
            last = max(i.last(T) for i in g)
            n = len(zones)
            ex.update(radius=T, zones=zones, final_block=last)
            Path("output/polygons/" + w + ".json").write_text(
                json.dumps(ex, separators=(",", ":")) + "\n"
            )
            print(
                w,
                len(g),
                m,
                k,
                T,
                last,
                n,
                round(((last + 1) * F0 + (F1 * last * (last + 1)) // 2) * 1e-6, 1),
                flush=True,
            )
            return
    print(w, "FAIL", len(g), len(options), flush=True)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("enable assertions")
    for name in sys.argv[1:]:
        plan(name)
