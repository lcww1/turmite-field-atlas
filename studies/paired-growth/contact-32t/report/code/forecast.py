"""Reproduce the recorded bounds, then seek a fresh closed family at the last home."""

from screen import *


def main25(live):
    first = improve(seed(), True, 34, [(-45, 46, 3)])
    need(
        [{k: str(v) for k, v in row.items()} for row in first]
        == read("report/reference/next-bounds.csv"),
        "registration",
    )
    q = list(scans())[-1]
    t, f = cuts(R, q)
    d = digitfield(f)
    probes = []
    chosen = None
    for band in range(34, 0, -1):
        if band > min(min(map(radius, orbit(p, d))) for p in (CENTRE, KEY)):
            continue
        for seeds in ([], [(-45, 46, 3)]):
            g = build(d, False, band, seeds)
            closed = (
                not g["outside"]
                and not g["failed"]
                and all(p in g["guard"] for p in (CENTRE, KEY))
            )
            probes.append(
                dict(
                    band=band,
                    seeds=str(seeds),
                    closed=int(closed),
                    outside=int(g["outside"]),
                    failed=len(g["failed"]),
                    circuits=len(g["loops"]),
                    poses=len(g["guard"]),
                    sites=len(g["sites"]),
                    ports=len(g["ports"]),
                )
            )
            if closed:
                chosen = seeds
                break
        if chosen is None and band <= 27 and solve(d, band, extras(d, band)):
            chosen = compact(d, band)
        if chosen is not None:
            break
    if not live:
        need(q["t"] == T1)
        if probes:
            save("bands.csv", probes)
    if chosen is None:
        print("No closed family under this search")
        return
    g = build(d, False, band, chosen)
    need(not g["outside"] and not g["failed"])
    ports, loops = thresholds(q, False, band, chosen)
    bounds = improve(q, False, band, chosen)
    print(
        "band",
        band,
        "extra",
        chosen,
        "fewest",
        [
            (r["pose"], r["dynamic"], r["initial"], r["visits"], r["phase"])
            for r in sorted(bounds, key=lambda z: z["dynamic"])[:6]
        ],
    )
    if not live:
        save(
            "next-seeds.csv",
            [
                dict(
                    home=t,
                    band=band,
                    extra=str(chosen),
                    loops=len(loops),
                    sites=len(g["sites"]),
                    poses=len(g["guard"]),
                    ports=len(ports),
                )
            ],
        )
        save("next-loops.csv", loops)
        save("next-ports.csv", ports)
        save("next-bounds.csv", bounds)


if __name__ == "__main__":
    main25("--live" in sys.argv)
