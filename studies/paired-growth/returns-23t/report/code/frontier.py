"""What must fail before a first write can switch the centre loop?"""

from guards import *
from itertools import combinations


def check(live=False):
    q = list(scans())[-1]
    t, b = cuts(R, q)
    d = digitfield(b)
    s = build(d)
    loops = s["loops"]
    where = {z: i for i, v in enumerate(loops) for z in v}
    families = set()
    for i, v in enumerate(loops):
        family = tuple(sorted({i, where[flip(v[0])]}))
        need(all(where[flip(p)] in family for p in v), "reflected component")
        families.add(family)
    central = next(k for k in families if where[CENTRE] in k)
    other = sorted(families - {central})
    # One row per single-family deletion when an exhaustive table is too large.
    depth = len(other) if len(other) <= 10 else 1
    rows = []
    for n in range(depth + 1):
        for removed in combinations(other, n):
            ids = sum(removed, ())
            remain = {p for p in where if where[p] not in ids}
            space, exterior = search(remain)
            if not ids:
                need(space == s["allowed"], "full")
            possible = sorted(
                opposite(p) for i in central for p in loops[i] if opposite(p) in space
            )
            rows.append(
                dict(
                    home=t,
                    tested_depth=depth,
                    families=len(other) + 1,
                    ignored=" ".join(map(str, ids)) or "none",
                    exterior=int(exterior),
                    options=len(possible),
                    poses=" ".join(map(str, possible)),
                )
            )
    heads = []
    for i, v in enumerate(loops):
        ports = sorted(opposite(p) for p in v if opposite(p) in s["ports"])
        heads.append(
            dict(
                home=t,
                guard=i,
                seed=v[0],
                length=len(v),
                candidates=len(ports),
                label=colour(v[0], d),
                members=" ".join(map(str, v)),
            )
        )
    print("Components", [(h["length"], h["candidates"]) for h in heads])
    print("Exclusions", [(h["ignored"], h["poses"]) for h in rows[: len(other) + 1]])
    if not live:
        need(q["t"] == T1, "end")
        save("frontier.csv", heads)
        save("relaxed.csv", rows)


if __name__ == "__main__":
    check("--live" in sys.argv)
