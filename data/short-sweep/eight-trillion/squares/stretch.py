"""A family of finite seeds with prescribed initial horizontal and vertical stretch."""

from collections import Counter
from replay import VECTORS
from certify import Block
import hashlib, json

if not __debug__:
    raise RuntimeError("keep assertions enabled")


def axis(v, c, n):
    if v < c:
        return (v - 2 * n,)
    if v >= c + 4:
        return (v + 2 * n,)
    return range(v - 2 * n, v + 2 * n + 1, 4)


def images(model, z, a, b):
    x, y = z
    c, d = model.locate(x, y)
    return [(i, j) for i in axis(x, c, a) for j in axis(y, d, b)]


def canonical(rule, head, t, tape):
    return dict(
        format="turmite-golly-state-v1",
        rule=rule,
        step=t,
        head=[*head, 1],
        cells=sorted(
            ([x, y, c] for (x, y), c in tape.items() if c),
            key=lambda row: (row[1], row[0]),
        ),
    )


def dump(state):
    return json.dumps(state, sort_keys=True, separators=(",", ":")) + "\n"


def digest(state):
    return hashlib.sha256(dump(state).encode()).hexdigest()


class Stretch:
    def __init__(self, model, word, a=0, b=0):
        assert isinstance(model, Block) and not model.failures
        assert a >= 0 and b >= 0 and (word * 7).startswith(model.w[: model.f + 1])
        self.m = model
        self.word = word
        self.a = a
        self.b = b
        tape = {}
        for z, v in model.support.items():
            for q in images(model, z, a, b):
                assert q not in tape
                tape[q] = v % len(word)
        x, y, d = model.head
        self.tape = tape
        self.pose = (x - 2 * a, y + 2 * b, d)
        self.seed = canonical(word, self.pose, 0, tape)
        self.D = model.D + (a + b) * 16 * model.f
        self.G = model.G + (a + b) * 16
        self.label = word + "-x" + str(a) + "-y" + str(b)

    def start(self, k):
        return k * self.D + self.m.extra * k * (k - 1) // 2

    def lift(self, k):
        a = self.a + k
        b = self.b + k
        for i, j, s in self.m.parts:
            reps = 1 + (a if s in (0, 1) else b if s in (2, 3) else 0)
            for r in range(reps):
                for u in range(i, j):
                    x, y, d, v = self.m.trace[u]
                    cx, cy = self.m.locate(x, y)
                    dx = (
                        (-2 * a + 4 * r) * (1 if s == 0 else -1)
                        if s in (0, 1)
                        else (-2 * a if x < cx else 2 * a)
                    )
                    dy = (
                        (-2 * b + 4 * r) * (1 if s == 3 else -1)
                        if s in (2, 3)
                        else (-2 * b if y < cy else 2 * b)
                    )
                    yield x + dx, y + dy, d, v, u

    def stepwise(self, blocks=4, save=()):
        state = self.tape.copy()
        x, y, d = self.pose
        l = r = x
        b = u = y
        time = 0
        seen = {(x, y)}
        prior = Counter()
        points = []
        captures = {}
        for k in range(blocks):
            counts = Counter()
            assert time == self.start(k)
            for i, j, h, v, z in self.lift(k):
                assert (x, y, d) == (i, j, h)
                if time in save:
                    captures[time] = canonical(self.word, (x, y, d), time, state)
                c = state.get((x, y), 0)
                assert c == v % len(self.word) and self.word[c] == self.m.w[v]
                counts[v] += 1
                prior[x, y] += 1
                state[x, y] = (c + 1) % len(self.word)
                d = (d + (1 if self.word[c] == "R" else -1)) % 4
                x += VECTORS[d][0]
                y += VECTORS[d][1]
                time += 1
                seen.add((x, y))
                if k:
                    l = min(l, x)
                    r = max(r, x)
                    b = min(b, y)
                    u = max(u, y)
                    diff = r - l - (u - b)
                    assert diff in (
                        self.m.W - self.m.H + 4 * (self.a - self.b),
                        self.m.W - self.m.H + 4 * (self.a - self.b) + 1,
                    )
            assert time == self.start(k + 1)
            assert (x, y, d) == (
                self.pose[0] - 2 * (k + 1),
                self.pose[1] + 2 * (k + 1),
                0,
            )
            assert counts == Counter(
                {
                    i: v + (16 * (self.a + self.b + 2 * k) if i < self.m.f else 0)
                    for i, v in self.m.level.items()
                }
            )
            l = min(p[0] for p in seen)
            r = max(p[0] for p in seen)
            b = min(p[1] for p in seen)
            u = max(p[1] for p in seen)
            L, R, B, U = self.m.K
            assert (l, r, b, u) == (
                L - 2 * (self.a + k + 1),
                R + 2 * (self.a + k + 1),
                B - 2 * (self.b + k + 1),
                U + 2 * (self.b + k + 1),
            )
            if time in save:
                captures[time] = canonical(self.word, (x, y, d), time, state)
            counts = Counter(prior.values())
            points.append(
                (
                    self.word,
                    self.a,
                    self.b,
                    k + 1,
                    time,
                    len(seen),
                    r - l + 1,
                    u - b + 1,
                    len(self.seed["cells"]),
                    counts[2],
                    counts[3],
                    counts[5],
                    counts[7],
                )
            )
        return points, captures
