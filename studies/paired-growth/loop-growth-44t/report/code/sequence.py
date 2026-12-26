from guards import *
from itertools import groupby


def check(live=False):
    start = digitfield(cuts(R, seed())[1])
    keys, loops = initial_guards()
    state = build(start, True, 27, [(-46, 7, 1)])
    guard = state["guard"]
    need(set(sum(loops, [])) == guard, "geometry")
    register = {
        (int(q["x"]), int(q["y"]), int(q["h"])): q
        for q in read("report/reference/next-ports.csv")
        if int(q["home"]) == ORIGIN
    }
    need(set(register) == set(state["ports"]) and len(register) == 197, "registered")
    dynamic = {
        ast.literal_eval(row["pose"]): int(row["dynamic"])
        for row in read("report/reference/next-bounds.csv")
    }
    need(set(dynamic) == set(register) and min(dynamic.values()) == 43, "bounds")
    at = ORIGIN
    firstRank = 0
    records = []
    allCuts = []
    reads = []
    contacts = []
    interesting = []
    used = set()
    signed = []
    seen = Counter()
    summary = []
    retry = 0
    end = ORIGIN
    recorded = {}
    nVerified = 0

    def snapshot(h, d):
        if h in recorded:
            need(d == recorded[h], "board")
        recorded[h] = d

    def close(outcome, until):
        summary.append(
            dict(
                home=at,
                until=until,
                reason=outcome,
                loops=len(state["loops"]),
                protected=len(state["guard"]),
                approaches=len(state["ports"]),
                admit_exterior=int(state["outside"]),
                stages=len(state["stages"]),
                skipped=len(state["failed"]),
                centre_locked=int(CENTRE in state["guard"]),
                marker_locked=int(KEY in state["guard"]),
                contacts=sum(seen.values()),
            )
        )

    def replace(now, r, d):
        nonlocal state, at, firstRank, start, seen
        state = build(d, extra=[(-45, 46, 3)])
        at = now
        firstRank = r
        start = d
        seen = Counter()

    for home, rank, f in frames():
        if home in used:
            continue
        used.add(home)
        if not live:
            need(home >= end, "home sequence", home, end)
        if state["failed"] and home != at:
            close("retry", home)
            replace(home, rank, f)
            retry += 1
        e = f.copy()
        tr = tape(H, e)
        end = home + len(tr)
        need(len(tr) % 8 == 4 and [p for p, c in tr] == orbit(H, f), "home", home)
        need((home - ORIGIN) % 8 == 4 * (rank % 2), "clock")
        if home < T1:
            for j, (p, c) in enumerate(tr):
                if radius(p) >= 27 and home + j < T1:
                    signed.append((home + j, *p, c, home, rank))
        nVerified += 1
        event = None
        for j, (p, c) in enumerate(tr):
            t = home + j
            if t >= T1:
                break
            if p in (CENTRE, KEY, (44, 4, 2), (44, 6, 2), (42, 1, 1), (43, 3, 2)):
                contacts.append(
                    dict(
                        clock=t,
                        home=home,
                        rank=rank,
                        offset=j,
                        pose=p,
                        digit=c,
                        phase=home % 8,
                    )
                )
            if p == CENTRE or p == KEY:
                old, b = preceding(home, f)
                x = b.copy()
                tr0 = tape(H, x)
                need(old + len(tr0) == home and x == f, "prior")
                snapshot(old, b)
                snapshot(home, f)
                interesting.extend(changes(old, b, [p]))
                interesting.extend(changes(home, f, [p]))
            if event is not None or p[:2] not in state["sites"]:
                continue
            need(
                p not in state["guard"] and (p[1] < 0 or p in state["ports"]),
                "blocked",
                p,
                t,
            )
            count = seen[p[:2]]
            need(
                c == (start[ix(p)] + count) % 10,
                "counter",
                t,
                p,
                c,
                start[ix(p)],
                count,
            )
            seen[p[:2]] += 1
            if at == ORIGIN:
                reads.append(
                    dict(clock=t, pose=p, read=c, home=home, rank=rank, phase=home % 8)
                )
                if p[1] >= 0:
                    need(rank >= int(register[p]["first"]), "bound")
            if c not in (0, 4):
                continue
            event = t
            snapshot(home, f)
            need(p in state["ports"], "port", p, c)
            # The exposed approaches and the rebuilt sets may
            # contain a 4. Verify every first switch from its own start digit.
            v0 = start[ix(p)]
            steps = next(i for i in range(10) if (v0 + i) % 10 in (0, 4))
            need(
                count == steps and c == (v0 + steps) % 10, "recomputed threshold", p, c
            )
            if at == ORIGIN:
                need(c == int(register[p]["switch"]), "registered switch", p, c)
            expect = 4 * (1 - colour(opposite(p), start))
            need(home % 8 == expect, "wrong phase", home, p, expect)
            partner = opposite(p)
            before = orbit(partner, f)
            need(len(before) > 0 and H not in before, "protected")
            edits = changes(home, f, list(dict.fromkeys([partner, CENTRE, KEY])))
            need(
                any(
                    r["clock"] == t and r["target"] == partner and r["opened"]
                    for r in edits
                ),
                "opening",
                t,
            )
            cut = next(
                (
                    r
                    for r in edits
                    if r["clock"] > t and r["target"] == partner and not r["opened"]
                ),
                None,
            )
            route = orbit(H, e)
            keep = partner in route
            if at == ORIGIN:
                row = register[p]
                need(
                    rank >= int(row["rank"])
                    and count + 1 == int(row["visits"])
                    and expect == int(row["phase"]),
                    "forecast",
                )
                need(
                    rank >= dynamic[p] and (rank != 43 or p in ((40, 1, 1), (40, 2, 2), (46, 6, 2), (48, 8, 2), (48, 9, 1))),
                    "lower bound",
                    rank,
                    p,
                )
                snapshot(home, f)
            if p[:2] in [(42, 1), (44, 4), (44, 6), (41, 0)]:
                snapshot(home, f)
            allCuts.extend(edits)
            records.append(
                dict(
                    start=at,
                    clock=t,
                    home=home,
                    rank=rank,
                    completed=rank - firstRank,
                    pose=p,
                    read=c,
                    initial=start[ix(p)],
                    visits=count + 1,
                    predicted_phase=expect,
                    actual_phase=home % 8,
                    cycle=len(before),
                    partner=partner,
                    first_loss=cut["clock"] if cut else "",
                    duration=cut["clock"] - t if cut else "",
                    loss_at=cut["site"] if cut else "",
                    at_next_home=int(keep),
                    next_home=end,
                    centre=int(CENTRE in route),
                    marker=int(KEY in route),
                )
            )
        if event is not None:
            close("switch", event)
            replace(end, rank + 1, e)
        elif state["failed"]:
            close("rebuild", end)
            replace(end, rank + 1, e)
    if not live:
        exact = []
        for path in sorted(Path("work/ordinal").glob("*/check")):
            for line in path.with_name("events").open():
                t, x, y, h, c, last, home, rank = map(int, line.split(","))
                if radius((x, y)) >= 27:
                    exact.append((t, x, y, h, c, home, rank - 1))
        need(exact == signed, "ranked events", len(exact), len(signed))
        final = list(scans())[-1]
        t, d = cuts(R, final)
        need(t <= T1 and final["t"] == T1, "end")
        if end <= T1:
            for p in state["sites"]:
                need((start[ix(p)] + seen[p]) % 10 == boardEnd(d, p), "end guard", p)
        close("end", T1)
        dest = Path("report/witness")
        (dest / "guard-boards.bin").write_bytes(
            b"".join(recorded[t] for t in sorted(recorded))
        )
        (dest / "guard-clocks.txt").write_text(
            "".join(str(t) + "\n" for t in sorted(recorded))
        )
        save(
            "frame-count.csv",
            [
                dict(
                    trips=nVerified,
                    events=len(exact),
                    upper_switches=len(records),
                    retries=retry,
                    boards=len(recorded),
                )
            ],
        )
        save("circuits.csv", summary)
    if live and records:
        interim = Path("work/outer-sample")
        interim.mkdir(exist_ok=True)
        (interim / "guard-boards.bin").write_bytes(b"".join(recorded[t] for t in sorted(recorded)))
        (interim / "guard-clocks.txt").write_text("".join(str(t)+"\n" for t in sorted(recorded)))
        with (interim / "guard-openings.csv").open("w") as f:
            writer = csv.DictWriter(f,fieldnames=list(records[0]),lineterminator="\n")
            writer.writeheader()
            writer.writerows(records)
    for name, rows in [
        ("first-visits", reads),
        ("guard-openings", records),
        ("projections", allCuts),
        ("targets", contacts),
        ("access", interesting),
    ]:
        if rows and not live:
            save(name + ".csv", rows)
        elif not live and name in ("first-visits","guard-openings"):
            header={"first-visits":"clock,pose,read,home,rank,phase",
                "guard-openings":"start,clock,home,rank,completed,pose,read,initial,visits,predicted_phase,actual_phase,cycle,partner,first_loss,duration,loss_at,at_next_home,next_home,centre,marker"}[name]
            (Path("report/data")/(name+".csv")).write_text(header+"\n")
    print("first", records[:1])
    print(
        "ranked frames",
        nVerified,
        len(signed),
        "switches",
        len(records),
        "retained",
        sum(x["at_next_home"] for x in records),
        "last",
        end,
        "retries",
        retry,
    )


def boardEnd(d, p):
    return d.get(p, 0) % 10


if __name__ == "__main__":
    check("--live" in sys.argv)
