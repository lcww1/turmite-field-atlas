"""Score the three entry hypotheses through the 16-pose loop at every monitored home."""

from guards import *
from candidates import LOW, HIGH, UP
import sys

APPEAR = 22430000000000
REF = 22570000000000
ENTRIES = [((41, 2, 1), 11), ((41, 3, 2), 10), ((42, 1, 1), 13)]


def check(live=False):
    qs = list(scans())
    ref = next(q for q in qs if q["t"] == REF)
    h, d = cuts(R, ref)
    f = digitfield(d)
    state = build(f)
    loop = orbit(CENTRE, f)
    need(
        len(loop) == 16
        and {p for p in state["ports"] if opposite(p) in loop}
        == {p for p, n in ENTRIES},
        "ports",
    )
    sites = sorted(set(z[:2] for z in loop))
    for z, n in ENTRIES:
        need((16 - loop.index(opposite(z))) % 16 == n, "distance")
        w = f.copy()
        w[ix(z)] = 1
        probe = orbit(z, w)
        need(probe[n] == CENTRE, "arc probe")
    result = []
    used = set()
    for t, r, a in frames():
        if t < REF or t in used:
            continue
        used.add(t)
        path = tape(H, a.copy())
        positions = [p for p, c in path]
        altered = [s for s in sites if R[a[ix(s)]] != R[f[ix(s)]]]
        for z, n in ENTRIES:
            if z not in positions:
                continue
            j = positions.index(z)
            nextpos = positions.index(CENTRE) if CENTRE in positions else None
            yes = altered == [z[:2]]
            if yes:
                need(nextpos == j + n, "distance", t, z)
            result.append(
                dict(
                    home=t,
                    clock=t + j,
                    entry=z,
                    digit=path[j][1],
                    phase=t % 8,
                    changed=altered,
                    eligible=int(yes),
                    local=n,
                    observed=nextpos - j if nextpos is not None else "",
                )
            )
    now, b = cuts(R, qs[-1])
    last = digitfield(b)
    rows = []
    for z in [ROOT, UP, CENTRE, KEY] + [p for p, n in ENTRIES]:
        circuit = orbit(z, last)
        rows.append(
            dict(
                home=now,
                pose=z,
                digit=last[ix(z)],
                period=len(circuit),
                centre=int(CENTRE in circuit),
                marker=int(KEY in circuit),
                at_home=int(H in circuit),
            )
        )
    if not live:
        need(qs[-1]["t"] == T1, "cutoff")
        save("last-circuits.csv", rows)
        csvout(
            "entry-test.csv",
            result,
            "home,clock,entry,digit,phase,changed,eligible,local,observed",
        )
    print(
        "Entry tests",
        len(result),
        "eligible",
        sum(r["eligible"] for r in result),
        "last",
        now,
        [(r["digit"], r["period"]) for r in rows],
    )


if __name__ == "__main__":
    check("--live" in sys.argv)
