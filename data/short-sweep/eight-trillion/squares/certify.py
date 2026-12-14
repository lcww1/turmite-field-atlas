"""Check a fixed double lap from a literal raw entrance, with unrestricted cuts."""

from collections import Counter
from pathlib import Path
from replay import initial, changes, VECTORS

if not __debug__:
    raise RuntimeError("keep assertions enabled")


def cyclic(n, m):
    assert n >= 6
    root = "L" * (n - 4) + "RLLR"
    return root[-m:] + root[:-m]


class Block:
    def __init__(self, word, start, pose, pad=8, band_only=False):
        self.w = word
        self.f = 4 if word.startswith("LRLLL") else 6
        assert (word * 2).startswith("LRLLL" if self.f == 4 else "LLRLLLL")
        self.start = start
        self.t, self.A, x, y, d, l, r, b, u, *_ = pose
        self.head = x, y, d
        assert d == 0 and y == u and (x, y) not in start
        if band_only:
            assert len(start) + 1 <= self.A
        else:
            assert len(start) + 1 == self.A
            assert sum(start.values()) == self.t
        self.K = (l, r, b, u)
        self.W = r - l + 1
        self.H = u - b + 1
        self.J = (l + pad, r - pad, b + pad, u - pad)
        self.C = (l - 2, r + 2, b - 2, u + 2)
        self.trace = []
        self.events = []
        field = start.copy()
        self.initial = set(field) | {(x, y)}
        self.visited = self.initial.copy()
        self.fresh = []
        self.box = []
        self.post = field
        self.level = Counter()
        flag = 0
        while True:
            assert len(self.trace) < 200000
            assert self.inside((x, y))
            n = field.get((x, y), 0)
            self.trace.append((x, y, d, n))
            self.box.append((l, r, b, u))
            self.fresh.append(flag)
            if u == self.C[3]:
                break
            self.level[n] += 1
            field[x, y] = n + 1
            d = (d + (1 if word[n % len(word)] == "R" else -1)) % 4
            x += VECTORS[d][0]
            y += VECTORS[d][1]
            flag = int((x, y) not in self.visited)
            self.visited.add((x, y))
            if x < l or x > r or y < b or y > u:
                l = min(l, x)
                r = max(r, x)
                b = min(b, y)
                u = max(u, y)
                self.events.append(
                    (
                        len(self.trace),
                        x,
                        y,
                        d,
                        self.A + len(self.visited) - len(self.initial),
                    )
                )
        self.D = len(self.trace) - 1
        self.G = len(self.visited) - len(self.initial)
        assert sum(self.fresh) == self.G
        assert (x, y, d) == (self.head[0] - 2, self.head[1] + 2, 0) and self.box[
            -1
        ] == self.C
        assert [q[3] for q in self.events] == [1, 2, 3, 0] * 2
        assert max(self.level) == self.f

    def inside(self, z):
        l, r, b, u = self.C
        x, y = z
        return l <= x <= r and b <= y <= u

    def candidates(self, side):
        # top and bottom use horizontal strips. East and west use vertical ones.
        j = side // 2
        a, b, c, d = self.J
        lo, hi = ((a, b), (c, d))[j]
        subset = [
            (i, p)
            for i, p in enumerate(self.trace)
            if (p[1] > d, p[1] < c, p[0] > b, p[0] < a)[side]
        ]
        for k in sorted(range(lo, hi - 2), key=lambda v: (abs(v), v)):
            parts = []
            for i, p in subset:
                if k <= p[j] < k + 4:
                    if not parts or parts[-1][1] != i:
                        parts.append([i, i + 1])
                    else:
                        parts[-1][1] += 1
            if len(parts) != 2:
                continue
            for p, q in parts:
                if p == 0 or q > self.D:
                    break
                x, y, e, _ = self.trace[p]
                dx, dy = VECTORS[e]
                if e != [1, 3, 2, 0][side] or (x, y)[j] != k + (
                    3 if dx + dy < 0 else 0
                ):
                    break
                if self.trace[q][:3] != (x + 4 * dx, y + 4 * dy, e):
                    break
                if Counter(s[3] for s in self.trace[p:q]) != {
                    v: 4 for v in range(self.f)
                }:
                    break
            else:
                yield k

    def locate(self, x, y):
        l, r, b, u = self.J
        a, c, e, f = self.cuts
        assert x < l or x > r or y < b or y > u
        return (a if y > u else c, e if x > r else f)

    def image(self, z):
        x, y = z
        c, d = self.locate(x, y)
        for dx in (-2,) if x < c else (2,) if x >= c + 4 else (-2, 2):
            for dy in (-2,) if y < d else (2,) if y >= d + 4 else (-2, 2):
                yield x + dx, y + dy

    def verify(self, cuts):
        self.cuts = cuts
        l, r, b, u = self.J
        a, c, e, f = cuts
        assert (
            l <= min(a, c)
            and max(a, c) + 3 <= r
            and b <= min(e, f)
            and max(e, f) + 3 <= u
        )
        roles = []
        for x, y, h, v in self.trace:
            cx, cy = self.locate(x, y)
            roles.append(
                (0 if y > u else 1)
                if cx <= x < cx + 4
                else (2 if x > r else 3)
                if cy <= y < cy + 4
                else -1
            )
        assert roles[0] == roles[-1] == -1
        assert all(roles[t - 1] == roles[t] == -1 for t, *_ in self.events)
        self.parts = []
        self.roles = roles
        i = 0
        while i < self.D:
            j = i + 1
            while j < self.D and roles[j] == roles[i]:
                j += 1
            side = roles[i]
            self.parts.append((i, j, side))
            if side != -1:
                x, y, d, v = self.trace[i]
                assert d == [1, 3, 2, 0][side]
                assert (x, y)[side // 2] == cuts[side] + (3 if d in (2, 3) else 0)
                dx, dy = VECTORS[d]
                assert self.trace[j][:3] == (x + 4 * dx, y + 4 * dy, d)
                assert Counter(q[3] for q in self.trace[i:j]) == {
                    v: 4 for v in range(self.f)
                }
            i = j
        assert [z for i, j, z in self.parts if z >= 0] == [0, 2, 1, 3] * 2
        self.extra = sum(j - i for i, j, s in self.parts if s >= 0)
        self.bonus = sum(sum(self.fresh[i:j]) for i, j, s in self.parts if s >= 0)
        assert self.extra == 32 * self.f and self.bonus == 32
        assert self.head[0] < a
        current = {r[:2] for r in self.trace}
        self.touched = len(current)
        queue = list(sorted(current))
        self.sites = current
        checks = []
        failures = []
        for z in queue:
            old = self.start.get(z, 0), z in self.initial
            for q in self.image(z):
                if self.inside(q) and q not in current:
                    current.add(q)
                    queue.append(q)
                new = self.post.get(q, 0), q in self.visited
                checks.append((z, q, old, new))
                if old != new:
                    failures.append((z, q, old, new))
        self.checks = checks
        self.failures = failures
        self.support = {z: self.start[z] for z in current if z in self.start}
        return len(failures) == 0

    def find(self, n=4):
        import itertools

        candidates = [list(itertools.islice(self.candidates(i), n)) for i in range(4)]
        for cuts in itertools.product(*candidates):
            if self.verify(cuts):
                return cuts
        raise ValueError((self.w, "no passing cuts", candidates))

    def summarize(self):
        return (
            self.w,
            self.t,
            self.A,
            *self.head[:2],
            self.W,
            self.H,
            self.D,
            self.G,
            self.extra,
            self.bonus,
            *self.cuts,
            len(self.sites),
            len(self.checks),
            len(self.support),
            *map(self.level.get, range(self.f + 1)),
        )


def load(word, path, pad=8):
    return Block(
        word,
        initial(Path(str(path) + ".start.csv")),
        changes(Path(str(path) + ".extents.csv"))[-1],
        pad,
    )


if __name__ == "__main__":
    import sys

    m = load(sys.argv[1], sys.argv[2])
    m.find()
    print(m.summarize())
    print(m.events)
    print(m.parts)
    print([(i, q) for i, q in enumerate(m.trace) if q[-1] == m.f])
