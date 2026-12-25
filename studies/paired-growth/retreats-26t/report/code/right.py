"""An over-approximation on a fixed window, with NO bound on exterior travel.
Only the order of the visits in the window is encoded. No exterior rules.
"""

import sys
from pathlib import Path
from itertools import combinations, product

sys.path.insert(0, "report/witness")
from pairs import age, budget


def build(N, K, labels=1, axis=1, west=0, force=None, keys=None):
    assert N in (15, 17, 19) and K >= 2 and -8 <= west <= 0
    clauses = []
    names = {}

    def v(*args):
        return names.setdefault(args, len(names) + 1)

    def add(*l):
        clauses.append(list(l))

    def eq(a, b, *guards):
        add(*guards, -a, b)
        add(*guards, a, -b)

    def fix(a, test):
        add(a if test else -a)

    dirs = ((0, 1), (1, 0), (0, -1), (-1, 0))
    cells = list(product(range(west, K + 1), range(4)))
    size = 2 * len(cells)

    def use(t, x, y, h):
        return v("visit", t, x, y, h)

    def left(t, x, y):
        return v("left", t, x, y)

    def digit(t, x, y, d):
        return v("digit", t, x, y, d)

    def phase(t, x, y, h):
        return v("phase", t, x, y, h)

    def ge(t, p, k):
        return v("atleast", t, *p, k)

    def earlier(t, p, q, *guard):
        # The earlier pose is required to have a strictly smaller rank.
        for k in range(size):
            add(*guard, -ge(t, p, k), ge(t, q, k + 1))

    def heads(x, y):
        return (x + y) % 2, (x + y) % 2 + 2

    for t in range(1, N + 1):
        if t <= 6:
            target = -2
        elif t <= 12:
            target = 0
        elif t == N:
            target = 2
        else:
            target = None
        # Landing may vary at contacts 6 and 12. Over-approximate those
        # choices by coupling each candidate to the same upper excursion.
        if t <= 5:
            lands = [-3]
        elif t == 6:
            lands = [-3, -5]
        elif t <= 11:
            lands = [-5]
        elif t == 12:
            lands = [-5, -7]
        elif t == N:
            lands = [-7]
        else:
            lands = []
        exits = {"W": [], "E": []}
        returns = {"W": [], "E": []}
        down = []
        allowed = []
        for x, y in cells:
            a, b = heads(x, y)
            u = use(t, x, y, a)
            w = use(t, x, y, b)
            z = left(t, x, y)
            ds = [digit(t, x, y, d) for d in range(10)]
            add(*ds)
            for i, j in combinations(ds, 2):
                add(-i, -j)
            for d, c in enumerate(ds):
                add(-c, z if 1 <= d <= 4 else -z)
                if labels:
                    eq(phase(t, x, y, a), phase(t, x, y, b) * (1 if d % 2 else -1), -c)
                if t < N:
                    for m, n in product((0, 1), repeat=2):
                        add(
                            -c,
                            -u if m else u,
                            -w if n else w,
                            digit(t + 1, x, y, (d + m + n) % 10),
                        )
            if force is not None and t == 1:
                fix(ds[force[x, y]], True)
            for h in (a, b):
                p = (x, y, h)
                e = use(t, *p)
                g = phase(t, *p)
                if labels:
                    add(-e, g)
                    if t < N:
                        eq(g, -phase(t + 1, *p), e)
                        add(-e, phase(t + 1, *p))
                    if axis and y == 0 and h == 0 and x != 0:
                        eq(g, v("untouched", t))
                if y == 0 and h == 0:
                    fix(e, x == 0)
                if y == 3 and h == 2:
                    if x not in lands:
                        fix(e, False)
                    else:
                        allowed.append(e)
                if x == K and h == 3:
                    returns["E"].append(p)
                if x == west and h == 1:
                    returns["W"].append(p)
                add(ge(t, p, 0))
                add(-ge(t, p, size))
                for turn in (-1, 1):
                    k = (h + turn) % 4
                    dx, dy = dirs[k]
                    xx, yy = x + dx, y + dy
                    other = turn * z
                    if west <= xx <= K and 0 <= yy <= 3:
                        q = (xx, yy, k)
                        eq(e, use(t, *q), other)
                        if labels:
                            eq(g, phase(t, *q), other)
                        earlier(t, p, q, -e, other)
                    elif yy == 4:
                        add(other, e if x == target else -e)
                        if x == target:
                            for land in lands:
                                if land >= west:
                                    earlier(
                                        t,
                                        p,
                                        (land, 3, 2),
                                        other,
                                        -e,
                                        -use(t, land, 3, 2),
                                    )
                            if min(lands) < west:
                                exits["W"].append((p, other))
                    elif yy < 0:
                        flag = v("down", t, *p)
                        eq(flag, e, other)
                        add(-other, -flag)
                        down.append(flag)
                    else:
                        exits["E" if xx > K else "W"].append((p, other))
        if allowed and min(lands) >= west:
            add(*allowed)
        for group in (allowed, down):
            for i, j in combinations(group, 2):
                add(-i, -j)
        # Pair each return with a distinct earlier exit on that side.
        # A strip landing farther west can also supply a west return.
        for side in ("W", "E"):
            used = {}
            for p in returns[side]:
                choices = []
                for q, other in exits[side]:
                    c = v("predecessor", t, *p, *q)
                    # A single departure cannot feed two different returns.
                    for z in used.setdefault((q, other), []):
                        add(-z, -c)
                    used[q, other].append(c)
                    choices.append(c)
                    add(-c, use(t, *q))
                    add(-c, -other)
                    earlier(t, q, p, -c)
                add(-use(t, *p), *choices)
        if t <= 13:
            for a, b in product(range(10), repeat=2):
                i = 10 * a + b
                if (
                    age(i) != t - 1
                    or budget(i) != 13 - t
                    or (t == 13 and 11 - max(a, b) > N - 13)
                ):
                    add(-digit(t, 0, 0, a), -digit(t, 1, 0, b))
    if keys is not None:
        keys.update(names)
    return len(names), clauses


def emit(path, N, K, labels=1, axis=1, west=0):
    n, clauses = build(N, K, labels, axis, west)
    print(N, K, labels, axis, west, n, len(clauses), flush=True)
    with open(path, "w") as f:
        f.write(f"p cnf {n} {len(clauses)}\n")
        for row in clauses:
            f.write(" ".join(map(str, row)) + " 0\n")


if __name__ == "__main__":
    emit(sys.argv[1], *map(int, sys.argv[2:]))
