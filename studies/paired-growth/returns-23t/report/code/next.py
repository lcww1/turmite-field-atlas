"""Expand protection at the final home only. No change to the run's radius-34 monitor."""

from discount import *

q = list(scans())[-1]
t, b = cuts(R, q)
d = digitfield(b)
rows = []
for k in (34, 33, 32):
    s = build(d, band=k)
    rows.append(
        dict(
            home=t,
            band=k,
            loops=len(s["loops"]),
            protected=len(s["guard"]),
            sites=len(s["sites"]),
            approaches=len(s["ports"]),
            unresolved=s["failed"],
        )
    )
    print(rows[-1])
need(
    not s["failed"]
    and not s["outside"]
    and all(d[ix(p)] not in (0, 4) for p in s["ports"]),
    "closed",
)
save("bands.csv", rows)
ports, loops = thresholds(q, False, 32)
save("expanded-ports.csv", ports)
save("expanded-loops.csv", loops)
scores = improve(q, False, 32)
save("expanded-bounds.csv", scores)
print(
    "Earliest",
    [
        (r["pose"], r["dynamic"], r["initial"], r["phase"])
        for r in scores
        if r["dynamic"] == min(z["dynamic"] for z in scores)
    ],
)
