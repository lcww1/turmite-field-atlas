"""Search optional finite presentations consistent with the closed-walk tests."""

from balance import *
import z3 as z


def complete(g, m, f):
    fixed = {}
    from collections import defaultdict

    choices = defaultdict(lambda: set(range(10)))
    hits = Counter()
    for _ in range(m):
        seen = set()
        for x, y, h, c in home(f):
            if y >= 0:
                p = x, y
                fixed.setdefault(p, c)
                choices[p] = {
                    w
                    for w in choices[p]
                    if (1 <= (w + hits[p]) % 10 <= 4) == (1 <= c <= 4)
                    and (p not in seen or (w + hits[p]) % 2 == 0)
                }
                hits[p] += 1
                seen.add(p)
    L = min(x for x, y in fixed) - 1
    R = max(x for x, y in fixed) + 2
    T = max(y for x, y in fixed) + 2
    cells = [(x, y) for y in range(T, -1, -1) for x in range(R, L - 1, -1)]
    s = z.Solver()
    north = {x: z.BoolVal(False) for x in range(L, R + 1)}
    odd = {p: z.Bool(f"o{x}_{y}") for p in cells for x, y in [p]}
    prefix = {}
    for p in cells:
        x, y = p
        if x == R:
            east = z.BoolVal(False)
        d = odd[p]
        prefix[p] = z.Xor(north[x], z.Xor(east, d) if (x + y) % 2 == 0 else east)
        s.add(z.Not(z.And(d, prefix[p])))
        if p in fixed:
            if y >= 3:
                choices[p] = {fixed[p]}
            s.add(
                z.Or(
                    [
                        z.And(d == (v % 2 == 1), prefix[p] == (v in (2, 4)))
                        for v in choices[p]
                    ]
                )
            )
        east = z.Xor(east, d)
        north[x] = z.Xor(north[x], d)
        if x == L:
            s.add(z.Not(east))
    result = s.check()
    print(g, m, result, len(fixed))
    if result != z.sat:
        return
    mod = s.model()
    truth = lambda a: z.is_true(mod.eval(a, model_completion=True))
    for p in fixed:
        fixed[p] = min(
            v
            for v in choices[p]
            if (v % 2 == 1) == truth(odd[p]) and (v in (2, 4)) == truth(prefix[p])
        )
    a = {
        p: fixed.get(p, 1 if truth(odd[p]) else 2 if truth(prefix[p]) else 0)
        for p in cells
    }
    for y in range(T + 1):
        row = sum(a[x, y] * (-1 if (x + y) % 2 else 1) for x in range(L, R + 1))
        x = L - 1
        # Any even correction can be made with two even digits of zero prefix.
        b, c = next(
            (b, c)
            for b in (0, 6, 8)
            for c in (0, 6, 8)
            if (row + (-1 if (x + y) % 2 else 1) * (b - c)) % 10 == 0
        )
        a[x, y] = b
        a[x - 1, y] = c
    out = [[x, y, d] for (x, y), d in sorted(a.items()) if d]
    print("nonzero pairs", len(out))
    Path(f"work/free-{g}-{m}.json").write_text(json.dumps(out) + "\n")


if __name__ == "__main__":
    import delayed

    for g in (65, 66, 76):
        complete(g, delayed.setting(g)[1], delayed.board(g)[0])
