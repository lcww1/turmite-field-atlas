"""Screen the exterior with a reduced subset of circuits at radius 46."""

from discount import *


def extras(d, band, level=46):
    seen = set()
    extra = []
    for x in range(-level, level + 1):
        for y in range(level + 1):
            if max(abs(x), y) != level:
                continue
            for h in range((x + y) % 2, 4, 2):
                z = (x, y, h)
                if z in seen:
                    continue
                a = orbit(z, d)
                seen.update(a)
                if min(map(radius, a)) >= band:
                    extra.append(z)
    return extra


def solve(d, band, extra):
    g = build(d, False, band, extra)
    return (
        not g["failed"]
        and not g["outside"]
        and all(z in g["guard"] for z in (CENTRE, KEY))
    )


def compact(d, band):
    a = extras(d, band)
    need(solve(d, band, a), "initial")
    size = 64
    while size:
        i = 0
        while i < len(a):
            b = a[:i] + a[i + size :]
            if solve(d, band, b):
                a = b
            else:
                i += size
        size //= 2
    print("retained", len(a), a[:8], flush=True)
    return a


def main():
    q = list(scans())[-1]
    t, f = cuts(R, q)
    d = digitfield(f)
    band = 27
    a = compact(d, band)
    s = build(d, False, band, a)
    print(
        "screen",
        band,
        len(s["loops"]),
        len(s["guard"]),
        len(s["sites"]),
        len(s["ports"]),
        s["failed"],
        s["outside"],
        flush=True,
    )
    rows, loops = thresholds(q, False, band, a)
    bounds = improve(q, False, band, a)
    save("next-seeds.csv", [dict(home=t, seed=z, band=band) for z in a])
    save("next-ports.csv", rows)
    save("next-loops.csv", loops)
    save("next-bounds.csv", bounds)
    print(
        "forecast",
        [
            (r["pose"], r["dynamic"], r["initial"], r["visits"], r["phase"])
            for r in sorted(bounds, key=lambda r: r["dynamic"])[:6]
        ],
    )


if __name__ == "__main__":
    main()
