"""The frozen placement search with the sampled home supplied directly."""
from translated import *

def locate(r,t,d):
    for k in range(4):

        def move(x, y, h):
            x -= 47
            y -= 10
            for _ in range(k):
                x, y = y, -x
            return x, y, (h + k) % 4

        shifts = [move(*p) for p in CIRCUIT]
        off = {
            (u + 132 * v): ((x, y) in ((47, 7), (47, 8)))
            for (u, v, h), (x, y, _) in zip(shifts, CIRCUIT, strict=True)
        }
        dx, dy, _ = shifts[4]
        for x in range(-51, 73):
            for y in range(5 + (x + k) % 2, 72, 2):
                j = ix((x, y))
                if d[j] != d[j + dx + 132 * dy] or not all(
                    (1 <= d[j + w] <= 4) == v for w, v in off.items()
                ):
                    continue
                qs = [(x + u, y + v, h) for u, v, h in shifts]
                need(orbit(qs[0], d) == qs[:4] and orbit(qs[4], d) == qs[4:])
                need(len({colour(p, d) for p in qs}) == 1)
                phase = (t + 4 * int(colour(qs[0], d) == colour(H, d))) % 8
                row = dict(
                    checkpoint=r["t"],
                    home=t,
                    x=x,
                    y=y,
                    rotation=k,
                    initial=d[j],
                    switch_phase=phase,
                )
                params = f"{t} {t + STEP}\n" + "".join(f"{ix(p)} {p[2]}\n" for p in qs)
                yield row, params.encode() + bytes(d), qs


