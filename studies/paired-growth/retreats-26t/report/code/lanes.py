"""Necessary interior conditions for the 13th height-four crossing. External routes optional.
Requires python-sat. A positive solution is independently replayed before any claim.
"""

from pysat.solvers import Solver
from pysat.formula import IDPool
from itertools import product, combinations
from collections import defaultdict
import sys, time, json
from pathlib import Path

sys.path.insert(0, "report/witness")
from pairs import age, budget
from lift import load, home, ix, supplied


def solve(group, N, lo, hi, closed=False, ctrl=False, solver="cadical195"):
    pool = IDPool()
    v = pool.id
    constraints = []

    def put(*q):
        constraints.append(list(q))

    def fix(p, b):
        put(p if b else -p)

    def same(p, q, cond=()):
        put(*cond, -p, q)
        put(*cond, p, -q)

    def unique(vs):
        put(*vs)
        for a, b in combinations(vs, 2):
            put(-a, -b)

    def mark(t, x, y, h):
        return v(("mark", t, x, y, h))

    def seen(t, x, y, h):
        return v(("seen", t, x, y, h))

    def digit(t, x, y, d):
        return v(("digit", t, x, y, d))

    def left(t, x, y):
        return v(("left", t, x, y))

    def out(t, x, y, h):
        return v(("out", t, x, y, h))

    dirs = ((0, 1), (1, 0), (0, -1), (-1, 0))

    def stop(k):
        if k <= 12:
            return k
        if k == N:
            return 13
        return 0

    def inlet(k):
        return -2 + 2 * ((k - 1) // 6) if k else None

    def landing(k):
        return (
            -3
            - 2 * ((k - 1) // 6)
            - 2 * ((k == 6 and group == 65) or (k == 12 and group != 76))
            if k
            else None
        )

    cells = list(product(range(lo, hi + 1), range(4)))

    def headings(x, y):
        a = (x + y) % 2
        return (a, a + 2)

    ref = load(group, 19)
    r0 = ref.copy()
    for t in range(1, N + 1):
        k = stop(t)
        i, j = inlet(k), landing(k)
        exits = []
        ext = defaultdict(list)
        if ctrl == 1:
            assert N == 19
        for x, y in cells:
            a, b = headings(x, y)
            w = left(t, x, y)
            if ctrl == 1:
                fix(digit(t, x, y, ref[ix(x, y)]), True)
            c = [digit(t, x, y, d) for d in range(10)]
            unique(c)
            u, z = seen(t, x, y, a), seen(t, x, y, b)
            q, r = mark(t, x, y, a), mark(t, x, y, b)
            for d, f in enumerate(c):
                put(-f, w if 1 <= d <= 4 else -w)
                same(q, r if d % 2 else -r, (-f,))
                if t < N:
                    for s1, s2 in product([0, 1], repeat=2):
                        put(
                            -f,
                            -u if s1 else u,
                            -z if s2 else z,
                            digit(t + 1, x, y, (d + s1 + s2) % 10),
                        )
            for h in (a, b):
                e = seen(t, x, y, h)
                m = mark(t, x, y, h)
                put(-e, m)
                before = v(("before", t, x, y, h))
                if (x, y, h) == (0, 0, 0) or not k:
                    fix(before, True)
                if k and (x, y, h) == (j, 3, 2):
                    fix(before, False)
                if t < N:
                    # Relative to the home label, visited poses stay aligned, others invert.
                    same(m, -mark(t + 1, x, y, h), (e,))
                    put(-e, mark(t + 1, x, y, h))
                if y == 0 and h == 0:
                    fix(e, x == 0)
                    if x != 0 and ctrl in (0, 3):
                        same(m, v(("axis", t)))
                if y == 3 and h == 2:
                    fix(e, x == j)
                dx, dy = dirs[h]
                if x - dx < lo or x - dx > hi:
                    ext["fromL" if dx > 0 else "fromR"].append(e)
                for s in (-1, 1):
                    f = (h + s) % 4
                    dx, dy = dirs[f]
                    xx, yy = x + dx, y + dy
                    o = out(t, x, y, f)
                    cond = (w if s == 1 else -w,)
                    same(e, o, cond)
                    if lo <= xx <= hi and 0 <= yy < 4:
                        same(m, mark(t, xx, yy, f), cond)
                        same(o, seen(t, xx, yy, f))
                        same(before, v(("before", t, xx, yy, f)), [-e, *cond])
                    elif yy == 4:
                        fix(o, x == i)
                        put(-e, *cond, before)
                    elif yy < 0:
                        exits.append(o)
                        if k:
                            put(-e, *cond, -before)
                    else:
                        ext["toR" if dx > 0 else "toL"].append(o)
        # Every occupied column outside the starts of the two paths
        # has an incoming edge from the side containing its own start.
        for x in range(lo, hi + 1):
            for y in range(4):
                for h in headings(x, y):
                    p = seen(t, x, y, h)
                    for start, pre in [(0, True), (j, False)] if k else [(0, True)]:
                        if start == x:
                            continue
                        d = 1 if start < x else 3
                        side = v(("before", t, x, y, h))
                        put(
                            -p,
                            -side if pre else side,
                            *[
                                seen(t, x, r, d)
                                for r in range(4)
                                if d in headings(x, r)
                            ],
                        )
        # First entry into a more distant column must arrive from the
        # near side, make a vertical step, then continue in the same
        # horizontal direction. A loop fed only by the far side cannot do that.
        for x in range(lo, hi + 1):
            if x > 0:
                direction = 1
            elif x < min(0, j or 0):
                direction = 3
            else:
                continue
            direct = []
            for y in range(4):
                if direction not in headings(x, y):
                    continue
                for rot in (1, -1):
                    vdir = (direction + rot) % 4
                    yy = y + dirs[vdir][1]
                    if yy not in range(4):
                        continue
                    u = v(("through", t, x, y, rot))
                    direct.append(u)
                    put(-u, seen(t, x, y, direction))
                    put(-u, -rot * left(t, x, y))
                    put(-u, rot * left(t, x, yy))
            for y in range(4):
                if direction in headings(x, y ^ 1):
                    put(-out(t, x, y, direction), *direct)
        if ctrl == 1:
            home(ref)
        exits = list(set(exits))
        # One southbound exit at an odd x, possibly outside the box.
        for a, b in combinations(exits, 2):
            put(-a, -b)
        if closed == 1:
            put(*exits)
            for arr in ext.values():
                for u in arr:
                    put(-u)
        else:
            for side in "LR":
                if (closed == 2 and side == "R") or (closed == 3 and side == "L"):
                    for z in ext["to" + side] + ext["from" + side]:
                        put(-z)
                S = sorted(set(ext["to" + side]))
                T = sorted(set(ext["from" + side]))
                # Starting and all strip contacts are internal. A net outward
                # crossing on one side means the axis exit is on that side.
                joint = S + T
                for bits in product([0, 1], repeat=len(joint)):
                    net = sum(bits[: len(S)]) - sum(bits[len(S) :])
                    clause = [-a if b else a for a, b in zip(joint, bits)]
                    if net not in (0, 1):
                        put(*clause)
                    else:
                        same(
                            v(("off", t, side)),
                            v("true") if net else -v("true"),
                            clause,
                        )
            fix(v("true"), True)
            unique(exits + [v(("off", t, s)) for s in "LR"])
        if t < N and ctrl == 0:
            # When the other northbound axis poses agree with H, the next
            # two trips must exit south at the same odd column.
            for x in range(lo, hi + 1):
                if x % 2:
                    same(out(t, x, 0, 2), out(t + 1, x, 0, 2), (-v(("axis", t)),))
            for side in "LR":
                if closed != 1:
                    same(
                        v(("off", t, side)), v(("off", t + 1, side)), (-v(("axis", t)),)
                    )
        if t <= 13:
            for a, b in product(range(10), repeat=2):
                p = 10 * a + b
                if age(p) != t - 1 or budget(p) != 13 - t:
                    put(-digit(t, 0, 0, a), -digit(t, 1, 0, b))
                if t == 13 and 11 - max(a, b) > N - 13:
                    put(-digit(t, 0, 0, a), -digit(t, 1, 0, b))
    print("vars", pool.top, "clauses", len(constraints), flush=True)
    tic = time.monotonic()
    with Solver(name=solver, bootstrap_with=constraints) as s:
        n = 0
        while s.solve():
            model = set(s.get_model())

            def get(x):
                return x in model

            dig = {
                (x, y): next(d for d in range(10) if get(digit(1, x, y, d)))
                for x, y in cells
            }
            # Remove spurious components entirely inside the box.
            failures = 0
            for t in range(1, N + 1):
                k = stop(t)
                vs = {
                    (x, y, h)
                    for x, y in cells
                    for h in headings(x, y)
                    if get(seen(t, x, y, h))
                }
                # Even with an arbitrary route outside the window, every
                # departure has to be reached from H. Allow a side exit
                # to re-enter through ANY used incoming port on that side.
                if closed != 1:
                    cone = set()
                    extras = set()
                    todo = [(0, 0, 0)]
                    while todo:
                        x, y, h = todo.pop()
                        if y == 4:
                            todo.append((landing(k), 3, 2))
                            continue
                        if y < 0:
                            continue
                        if not lo <= x <= hi:
                            bx, d = (lo, 1) if x < lo else (hi, 3)
                            for j in range(4):
                                if d in headings(bx, j):
                                    pose = (bx, j, d)
                                    if pose in vs:
                                        todo.append(pose)
                                    else:
                                        extras.add(seen(t, *pose))
                            continue
                        if (x, y, h) in cone:
                            continue
                        cone.add((x, y, h))
                        h = (h + (-1 if get(left(t, x, y)) else 1)) % 4
                        dx, dy = dirs[h]
                        todo.append((x + dx, y + dy, h))
                    if not vs.issubset(cone):
                        extra = sorted(extras) + sorted(
                            set(
                                (-1 if get(left(t, x, y)) else 1) * left(t, x, y)
                                for x, y, h in cone
                            )
                        )
                        for pose in sorted(vs - cone):
                            s.add_clause([-seen(t, *pose)] + extra)
                        failures += 1
                while vs:
                    path = []
                    p = next(iter(vs))
                    while p in vs:
                        vs.remove(p)
                        path.append(p)
                        x, y, h = p
                        h = (h + (-1 if get(left(t, x, y)) else 1)) % 4
                        dx, dy = dirs[h]
                        p = x + dx, y + dy, h
                        if p[1] == 4:
                            p = landing(k), 3, 2
                    if p in path:
                        cycle = path[path.index(p) :]
                        clause = [-seen(t, *p)] + [
                            (1 if not get(left(t, x, y)) else -1) * left(t, x, y)
                            for x, y, h in cycle
                        ]
                        s.add_clause(clause)
                        failures += 1
            if not failures:
                print(
                    "SAT",
                    group,
                    N,
                    lo,
                    hi,
                    closed,
                    ctrl,
                    "refinements",
                    n,
                    round(time.monotonic() - tic, 3),
                )
                result = dict(
                    group=group,
                    N=N,
                    lo=lo,
                    hi=hi,
                    closed=closed,
                    initial=[[x, y, c] for (x, y), c in dig.items()],
                    pairs=[
                        next(
                            10 * i + j
                            for i, j in product(range(10), repeat=2)
                            if get(digit(t, 0, 0, i)) and get(digit(t, 1, 0, j))
                        )
                        for t in range(1, N + 1)
                    ],
                )
                result["cuts"] = {
                    x: [
                        "".join(
                            ((">" if h == 1 else "<") + str(y))
                            for y in range(4)
                            for h in (1, 3)
                            if (h == 1) == ((x + y) % 2 == 1)
                            and get(seen(t, x if h == 1 else x - 1, y, h))
                        )
                        for t in range(1, N + 1)
                    ]
                    for x in range(lo + 1, hi + 1)
                }
                print(json.dumps(result))
                return
            n += 1
            if n >= 20000:
                print("budget exhausted")
                return
            if n % 100 == 0:
                print("refining", n, flush=True)
        print(
            "UNSAT",
            group,
            N,
            lo,
            hi,
            closed,
            ctrl,
            "refinements",
            n,
            round(time.monotonic() - tic, 3),
        )


if __name__ == "__main__":
    solve(*map(int, sys.argv[1:7]), *sys.argv[7:])
