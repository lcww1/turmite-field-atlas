"""A measured interruption at y=2 and two constructed one-gap examples."""

from pairs import *

MEASURED = 21136968641932


def summary(f, n):
    entries = []
    out = []
    schedule = []
    for k in range(n):
        v = pair(f)
        tr = home(f)
        w = pair(f)
        a, b = crossing(tr, 2)
        if a is None:
            schedule.append("-")
        else:
            entries.append(projection(tr, 2))
            require(
                (a, b)
                == (
                    ((0, 2, 0), (-1, 1, 2))
                    if len(entries) < 7
                    else ((2, 2, 0), (-3, 1, 2))
                )
            )
            schedule.append("x" if len(entries) < 7 else "+")
        out.append([k + 1, len(tr), v, w, a, b])
    return "".join(schedule), entries, out


def check():
    a, expected, measured = summary(field(MEASURED), 9)
    require(a == "xxxx--xx+")
    require([r[1] for r in measured] == [28, 28, 20, 20, 4, 12, 28, 28, 36])
    require(sum(r[1] for r in measured[:-1]) + MEASURED == 21136968642100)
    f = field(MEASURED)
    for _ in range(4):
        home(f)
    saved = f.copy()
    for v in (14, 24):
        require(pair(f) == v)
        home(f)
    require(pair(f) == 34 and f[ix(-1, 0)] == 7 and f[ix(-1, 1)] == 5)
    require(saved[ix(-1, 0)] == 4 and saved[ix(-1, 1)] == 4)
    require(f[78 * 132 :] == saved[78 * 132 :])
    print("Measured", a, measured)
    examples = []
    for c in [1, 2]:
        f = field(MEASURED)
        for y, row in enumerate([[1, 2, c, 5, 1], [1, 2, 2, 5, 2, 1]]):
            for x, d in enumerate(row, -3):
                f[ix(x, y)] = f[ix(x, -1 - y)] = d
        examples.append(f.copy())
        schedule, reads, rows = summary(f, 8)
        require(schedule == ("xxx-xxx+" if c == 1 else "xxxxxx-+"))
        require(reads == expected)
        print("Constructed", schedule, "trip lengths", [r[1] for r in rows])
    require(
        [j for j, (a, b) in enumerate(zip(*examples)) if a != b]
        == [ix(-1, -1), ix(-1, 0)]
    )


if __name__ == "__main__":
    check()
