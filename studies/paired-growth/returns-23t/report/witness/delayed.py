"""The second shift on the thirteenth contact, after intervening silent trips."""

from pairs import *
from balance import faults


def setting(g):
    if g in (65, 130):
        return 65, 23
    if g in (66, 131):
        return 66, 21
    return 76, 21


def board(g):
    key, n = setting(g)
    s, logs = supplied(g, 13)
    f = bytearray(20064)
    for (x, y), c in s.items():
        f[ix(x, y)] = f[ix(x, -1 - y)] = c
    # Upper interior rows in order y=0,1,2. Rightmost column is x=3.
    if key == 65:
        x0 = -7
        a = ["19114861100", "19517273110", "11111271131"]
    else:
        x0 = -6
        a = (
            ["1119151100", "1114473110", "1132491131"]
            if key == 76
            else ["1119151100", "1114473110", "1232491131"]
        )
    for y, line in enumerate(a):
        require(x0 + len(line) == 4)
        for x, c in enumerate(map(int, line), x0):
            f[ix(x, y)] = f[ix(x, -1 - y)] = c
    return f, logs


def test():
    totals = Counter()
    for g in [*range(65, 91), *range(130, 141)]:
        key, n = setting(g)
        f, logs = board(g)
        tr = []
        for t in range(n):
            path = home(f)
            seen = {}
            for x, y, h, c in path:
                if (x, y) in seen:
                    old, head = seen[x, y]
                    require(old % 2 == 1 and h == head ^ 2, "double", g, t, x, y)
                    seen[x, y] = (0, h)
                else:
                    seen[x, y] = (c, h)
            require(len(set(r[:3] for r in path)) == len(path))
            want = logs[t] if t < 12 else logs[12] if t == n - 1 else []
            require(projection(path) == want, g, t)
            if want:
                u, v = crossing(path)
                j = t if t < 12 else 12
                extra = int((j == 5 and key == 65) or (j == 11 and key != 76))
                require(
                    u == (-1 + 2 * (j // 6), 3, 0)
                    and v == (-2 - 2 * (j // 6) - 2 * extra, 2, 2)
                )
            tr.append(path)
        if g == key:
            # Independent alternative. Interior read digits may differ,
            # every pose and upper-strip digit must still agree exactly.
            z = bytearray(len(f))
            for x, y, c in json.loads((P / f"free-{g}-{n}.json").read_text()):
                require(0 <= y and 0 < c < 10)
                z[ix(x, y)] = z[ix(x, -1 - y)] = c
            require(not any(faults(z)))
            for step, path in enumerate(tr):
                match = home(z)
                require([q[:3] for q in path] == [q[:3] for q in match])
                require(projection(path) == projection(match))
                require(not any(faults(z)), g, step)
            print("Template", g, "trip lengths", list(map(len, tr)))
        totals[key, n] += 1
    print("Replayed", sum(totals.values()), dict(totals))


if __name__ == "__main__":
    test()
