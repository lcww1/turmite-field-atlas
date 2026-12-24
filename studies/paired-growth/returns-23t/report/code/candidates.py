"""Track both candidates even after a change in the original six circuits."""

from guards import *
import sys

UP = (42, 6, 2)
LOW = [ROOT, (41, 2, 3), (41, 3, 0), (42, 3, 1)]
HIGH = [
    UP,
    (41, 6, 3),
    (41, 5, 2),
    (40, 5, 3),
    (40, 6, 0),
    (41, 6, 1),
    (41, 7, 0),
    (40, 7, 3),
    (40, 8, 0),
    (41, 8, 1),
    (41, 7, 2),
    (42, 7, 1),
]


def locked(loop, d):
    return all(advance(z, d[ix(z)]) == q for z, q in zip(loop, loop[1:] + loop[:1]))


def check(live=False):
    d = digitfield(cuts(R, seed())[1])
    sites = {p[:2] for p in LOW + HIGH} | {
        (43, 1),
        (43, 0),
        (44, 0),
        (44, 1),
        (43, 2),
        (43, 3),
        (44, 2),
        (44, 3),
        (42, 1),
    }
    arrive = []
    changes = []
    touch = []
    used = set()
    snap = {}
    for a in [LOW, HIGH]:
        changes.append(
            dict(
                home=ORIGIN,
                clock=ORIGIN,
                target=a[0],
                event="initial",
                pose="",
                digit="",
                closed=int(locked(a, d)),
            )
        )
    for home, rank, f in frames():
        if home in used:
            continue
        used.add(home)
        need(all(f[ix(z)] == d[ix(z)] for z in sites), "missing contact", home)
        path = tape(H, f.copy())
        active = [locked(a, f) for a in [LOW, HIGH]]
        for a, closed in zip([LOW, HIGH], active):
            if closed:
                need(not set(a).intersection(z for z, c in path), "forbidden approach")
        for j, (p, c) in enumerate(path):
            t = home + j
            if t < T0 or t >= T1 or p[:2] not in sites:
                continue
            need(d[ix(p)] == c, "read", p, c, t)
            if p in [ROOT, UP, (43, 1, 2), CENTRE]:
                snap[home] = bytes(f)
                length = 1
                model = "other"
                if p == ROOT:

                    def match(values):
                        return all(d[ix(z)] == val for z, val in values.items())

                    if match(
                        {
                            (42, 2): 1,
                            (43, 2): 1,
                            (43, 3): 7,
                            (44, 3): 7,
                            (44, 2): 8,
                            (43, 1): 0,
                            (42, 1): 5,
                        }
                    ):
                        model = "firstPass"
                        length = 9
                    if match(
                        {
                            (42, 2): 3,
                            (43, 2): 3,
                            (43, 3): 8,
                            (44, 3): 8,
                            (44, 2): 9,
                            (43, 1): 1,
                            (44, 1): 7,
                            (44, 0): 6,
                        }
                    ):
                        model = "centrePrefix"
                        length = 9
                    if match(
                        {
                            (42, 2): 3,
                            (43, 2): 3,
                            (43, 3): 8,
                            (44, 3): 8,
                            (44, 2): 9,
                            (43, 1): 1,
                            (42, 1): 6,
                            (44, 1): 7,
                            (44, 0): 6,
                            (43, 0): 0,
                        }
                    ):
                        model = "centrePass"
                        length = 13
                word = "".join(str(x) for z, x in path[j : j + length])
                if length > 1:
                    need(
                        word
                        == {
                            "firstPass": "117782052",
                            "centrePrefix": "338894176",
                            "centrePass": "3388941760264",
                        }[model]
                        and path[j + length][0]
                        == ((43, 0, 3) if model == "centrePrefix" else (41, 2, 3)),
                        "local trace",
                    )
                arrive.append(
                    dict(
                        raw13="".join(str(x) for z, x in path[j : j + 13]),
                        home=home,
                        rank=rank,
                        clock=t,
                        offset=j,
                        phase=home % 8,
                        pose=p,
                        read=c,
                        test=model,
                        digits=word,
                    )
                )
            touch.append(
                dict(
                    home=home,
                    clock=t,
                    pose=p,
                    read=c,
                    lower=int(active[0]),
                    upper=int(active[1]),
                )
            )
            d[ix(p)] = (c + 1) % 10
            for a in [LOW, HIGH]:
                if p[:2] not in [q[:2] for q in a]:
                    continue
                after = locked(a, d)
                d[ix(p)] = c
                before = locked(a, d)
                d[ix(p)] = (c + 1) % 10
                if before != after:
                    snap[home] = bytes(f)
                    changes.append(
                        dict(
                            home=home,
                            clock=t,
                            target=a[0],
                            event="close" if after else "release",
                            pose=p,
                            digit=c,
                            closed=int(after),
                        )
                    )
    for n, rows, keys in [
        (
            "candidate-arrivals",
            arrive,
            "home,rank,clock,offset,phase,pose,read,test,digits,raw13",
        ),
        ("candidate-circuits", changes, "home,clock,target,event,pose,digit,closed"),
        ("candidate-reads", touch, "home,clock,pose,read,lower,upper"),
    ]:
        csvout(n + ".csv", rows, keys)
    if not live:
        last = list(scans())[-1]
        need(last["t"] == T1, "final")
        end = digitfield(board(last))
        need(all(d[ix(z)] == end[ix(z)] for z in sites), "end")
        W = Path("report/witness")
        W.joinpath("candidate.txt").write_text(
            "".join(str(t) + "\n" for t in sorted(snap))
        )
        W.joinpath("candidate.bin").write_bytes(b"".join(snap[t] for t in sorted(snap)))
    print(
        "Events",
        len(touch),
        "arrival counts",
        Counter((r["pose"], r["read"]) for r in arrive),
        "candidate digits, closed",
        [(d[ix(a[0])], locked(a, d)) for a in (LOW, HIGH)],
    )


if __name__ == "__main__":
    check("--live" in sys.argv)
