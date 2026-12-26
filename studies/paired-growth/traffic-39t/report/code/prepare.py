"""Use the measured thirty-eight-trillion state and the independently stored side-152 landing."""

from live import *

I = Path("report/input")


def seed(name="thirty-eight-trillion"):
    p = I / name
    return dict(
        zip(
            "t side x y h west east south north visited off len".split(),
            map(int, p.with_suffix(".head").read_text().split()),
        ),
        src=p.with_suffix(".bin"),
    )


def ring(i):
    l, r, b, t = -55 + i, 76 - i, -76 + i, 75 - i
    return {(x, y) for x in (l, r) for y in range(b, t + 1)} | {
        (x, y) for y in (b, t) for x in range(l, r + 1)
    }


def initial():
    a = seed("arrival-152")
    r = seed()
    home, f = nearest(R, a)
    g = board(r)
    arc = reverse_arc(R, sprout(152), g)
    need(
        home == 460487120320 and pose(r) == (2, 0, 2) and r["t"] == 38 * 10**12, "time"
    )
    need(
        arc == reverse_arc(R, sprout(152), f)
        and arc[-1] == (-56, 0, 0)
        and len(arc) == 570,
        "arc",
    )
    need(all(f.get(p[:2], 0) == g.get(p[:2], 0) for p in arc), "changed")
    # Previous western passages. The 36--37 trillion window added
    # exactly two departures on each of 80 sites, including four new ones.
    older={(-46,y) for y in range(-48,48) if y < -10 or y>=10}
    recent={(-46,y) for y in range(-48,48) if y < -8 or y>=8}
    need(all(g[p]-f[p]==int(p in older)+2*int(p in recent)
             for k in range(10) for p in ring(k)),
         "exact outer-layer differences from the side-152 landing")
    _, b = cuts(R, r)
    need(all(b[x, y] == b[x, -1 - y] for x, y in b), "reflection")
    return f, g, arc


def mask():
    f, g, arc = initial()
    from collections import defaultdict

    flags = defaultdict(int)
    for i in range(16):
        for p in ring(i):
            flags[p] |= 1 << i
    for x, y, h in arc:
        flags[x, y] |= 1 << 16
    for p in rawtest()[0]:
        flags[p] |= 1 << 17
    for x in [-56, -55]:
        for y in range(76):
            flags[x, y] |= 1 << 18
    return flags


if __name__ == "__main__":
    a = mask()
    (I / "watch.txt").write_text(
        "".join(f"{x} {y} {m}\n" for (x, y), m in sorted(a.items()))
    )
    print(len(a), [sum(bool(v & 1 << i) for v in a.values()) for i in range(19)])
