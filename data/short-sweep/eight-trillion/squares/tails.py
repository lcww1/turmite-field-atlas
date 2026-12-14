"""Compare infinite forward head paths up to independent time shifts and square-lattice isometry."""

from dataclasses import dataclass
from itertools import combinations
from certify import Block

if not __debug__:
    raise RuntimeError("keep assertions enabled")


@dataclass
class Gap:
    before: bytes
    repeat: bytes
    after: bytes

    def size(self, k):
        return len(self.before) + k * len(self.repeat) + len(self.after)

    def code(self, k):
        return self.before + self.repeat * k + self.after


def same_onward(x, y, n, m):
    # Equality for powers 0 and 1 with the same length increment suffices by word cancellation.
    assert n >= 0 and m >= 0
    if len(x.repeat) != len(y.repeat):
        return False
    if x.code(n) != y.code(m) or x.code(n + 1) != y.code(m + 1):
        return False
    if len(x.before) > len(y.before):
        x, y, n, m = y, x, m, n
    assert y.before.startswith(x.before)
    E = y.before[len(x.before) :]
    assert x.repeat * n + x.after == E + y.repeat * m + y.after
    assert x.repeat + E == E + y.repeat
    return True


def rotate(x, y, d):
    return ((x, y), (y, -x), (-x, -y), (-y, x))[d % 4]


class Tail:
    def __init__(self, b):
        assert isinstance(b, Block)
        self.w = b.w
        self.f = b.f
        self.t = b.t
        self.D = b.D
        self.extra = b.extra
        raw = bytes(v[3] for v in b.trace[:-1])
        self.marks = [i for i, v in enumerate(raw) if v == b.f]
        self.m = len(self.marks)
        self.stats = tuple(
            b.level[i] - b.level[i + 1] for i in range(1, self.f - 1)
        ) + (self.m,)
        self.gaps = []
        self.points = []
        for l, r in zip(self.marks, self.marks[1:] + [b.D + self.marks[0]]):
            assert b.roles[l] == -1
            x, y, d, _ = b.trace[l]
            a, c = b.locate(x, y)
            xsign = -2 if x < a else 2
            ysign = -2 if y < c else 2
            offset = sum(q - p for p, q, s in b.parts if s >= 0 and q <= l)
            self.points.append((x, y, d, xsign, ysign, l, offset))
            rep = []
            for start in [0, b.D]:
                for p, q, s in b.parts:
                    if s >= 0 and l <= p + start < r:
                        assert q + start <= r
                        rep.append((p + start, q + start, start))
            a = raw + raw
            assert len(rep) <= 1, (self.w, l, r, rep)
            if not rep:
                self.gaps.append(Gap(a[l:r], b"", b""))
            else:
                i, j, start = rep[0]
                self.gaps.append(
                    Gap(a[l:j] + (a[i:j] if start else b""), a[i:j], a[j:r])
                )
        for k in range(2):
            for i, g in enumerate(self.gaps):
                assert self.point(k + (i + 1) // self.m, (i + 1) % self.m)[
                    0
                ] - self.point(k, i)[0] == g.size(k)
        assert sum(len(g.repeat) for g in self.gaps) == b.extra

    def point(self, k, i):
        x, y, d, xs, ys, t, off = self.points[i]
        return (
            self.t + self.D * k + self.extra * k * (k - 1) // 2 + t + off * k,
            x + xs * k,
            y + ys * k,
            d,
        )

    def align(self, b, j):
        # Match our first maximum-read event of block k to event j of block k+delta.
        assert self.f == b.f and self.m == b.m
        shift = None
        for i, g in enumerate(self.gaps):
            extra, h = divmod(i + j, self.m)
            v = b.gaps[h]
            if len(g.repeat) != len(v.repeat):
                return ("slope", i)
            if not g.repeat:
                if g.size(0) != v.size(0):
                    return ("constant", i)
            else:
                a, s = divmod(g.size(0) - v.size(0), len(g.repeat))
                if s:
                    return ("residue", i)
                implied = a - extra
                if shift is None:
                    shift = implied
                if shift != implied:
                    return ("inconsistent", i)
        assert shift is not None
        l = max(0, -shift)
        r = l + shift
        for i, g in enumerate(self.gaps):
            extra, h = divmod(i + j, self.m)
            v = b.gaps[h]
            if not same_onward(g, v, l, r + extra):
                return ("raw", i)
        t, x, y, d = self.point(l, 0)
        u, w, z, h = b.point(r, j)
        turn = (h - d) % 4
        xx, yy = rotate(x, y, turn)
        dx = w - xx
        dy = z - yy
        for k in range(3):
            for i in range(self.m):
                extra, a = divmod(i + j, self.m)
                T, X, Y, D = self.point(l + k, i)
                U, M, N, H = b.point(r + k + extra, a)
                X, Y = rotate(X, Y, turn)
                assert (
                    U - T == u - t
                    and D + turn == H % 4 + 4 * ((D + turn) // 4)
                    and (X + dx, Y + dy) == (M, N)
                )
        return ("match", j, shift, t, u, turn, dx, dy)

    def compare(self, b):
        if self.f != b.f:
            return [("speed", 0)]
        if self.stats != b.stats:
            return [("counts", 0)]
        return [self.align(b, j) for j in range(self.m)]


def compare(templates):
    result = []
    reps = []
    classes = {}
    aligned = []
    for i, a in enumerate(templates):
        matches = set()
        for b in templates[:i]:
            codes = a.compare(b)
            for j, out in enumerate(codes):
                result.append((a.w, b.w, j, *out[:2]))
                if out[0] == "match":
                    matches.add(classes[b.w])
                    aligned.append((a.w, b.w, *out[1:]))
            if classes[b.w] in matches:
                assert any(x[0] == "match" for x in codes)
        assert len(matches) <= 1
        if not matches:
            reps.append(a.w)
            classes[a.w] = a.w
        else:
            classes[a.w] = matches.pop()
    for a, b in combinations(templates, 2):
        same = classes[a.w] == classes[b.w]
        assert same == any(x[0] == "match" for x in a.compare(b))
    return result, classes, aligned
