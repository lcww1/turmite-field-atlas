"""Independently align logged close approaches, ranked outer events and
the complete count ledger. A first-switch test expires on that switch."""

from walk21 import *
from guards import colour
from collections import Counter

WEST = [(46, 9, 1), (46, 10, 2)]
SITES = [(47, 10, 1), (47, 9, 0), CENTRE, KEY, (42, 1, 1), (42, 22, 2)] + WEST


def audit(live=False):
    ready = sorted(Path("work/ordinal").glob("*/check"))
    need(ready)
    upto = int(ready[-1].parent.name)
    if not live:
        need(len(ready) == 100 and upto == T1)
    snap = next(r for r in scans() if r["t"] == upto and r["kind"] == "C")
    initial = board(seed())
    last = board(snap)
    past = read("report/reference/junction.csv")
    pairs = [dict(circuit="gate44", port=r["pose"], visits=r["visits"], digit=r["digit"],
                  phase=r["phase"], read=r["read"], bound=r["trip"])
             for r in read("report/reference/gate44.csv")]
    targets = {p[:2] for p in SITES} | {
        ast.literal_eval(r["port"])[:2] for r in past + pairs
    }
    watch = defaultdict(list)
    raw = read("work/run/walk.links" if live else "report/raw/walk.links")
    for v in raw:
        p = int(v["x"]), int(v["y"])
        if p in targets and int(v["t"]) < upto:
            watch[p].append(
                tuple(map(int, [v[k] for k in ("t", "x", "y", "h", "read", "home")]))
            )
    # The compact register now includes (42,22). The full
    # outer log still records every departure and is compared with the replay.
    registered={tuple(map(int,ln.split()[:2])) for ln in Path("report/input/links.txt").read_text().splitlines()}
    omitted=targets-registered
    need(not omitted, omitted)
    if not live:
        with Path("report/raw/walk.outer").open() as source:
            next(source)
            for line in source:
                if ",42,22," in line:
                    t,x,y,h,v,prev,home=map(int,line.split(","))
                    if (x,y) in omitted:watch[x,y].append((t,x,y,h,v,home))
    times = {e[0] for rows in watch.values() for e in rows}
    idx = {}
    for ok in ready:
        with ok.with_name("events").open() as f:
            for line in f:
                t = int(line.split(",", 1)[0])
                if live and ",42,22," in line:
                    t,x,y,h,v,old,home,rank=map(int,line.split(","))
                    if (x,y) in omitted:
                        watch[x,y].append((t,x,y,h,v,home))
                        times.add(t)
                if t in times:
                    t, x, y, h, v, old, home, rank = map(int, line.split(","))
                    idx[t] = ((t, x, y, h, v, home), rank)
    need(set(idx) == times)
    for p in targets:
        a, b = initial[p], last[p]
        need(b - a == len(watch[p]), p, a, b, len(watch[p]))
        for i, v in enumerate(watch[p]):
            need(v == idx[v[0]][0] and v[4] == (a + i) % 10)
    results = []
    for name, table in [("four", past), ("ring44", pairs)]:
        ports = {ast.literal_eval(r["port"])[:2]: r for r in table}
        need(len(ports) == len(table))
        expiry = min(
            (v[0] for p in ports for v in watch[p] if v[4] in (0, 4)), default=upto
        )
        first = []
        for p, r in ports.items():
            u = ast.literal_eval(r["port"])
            visit = int(r.get("visits", r.get("visit")))
            digit = int(r.get("initial") if name == "four" else r["digit"])
            legal = int(r.get("eligible", 1))
            bound = r.get("bound", r.get("switch_trip_bound"))
            data = [v for v in watch[p] if v[0] <= expiry]
            need(
                initial[p] % 10 == digit and len(data) <= visit and (not data or legal)
            )
            need(all(v[1:4] == u for v in data))
            winner = bool(data and data[-1][0] == expiry)
            if winner:
                t, x, y, h, v, home = data[-1]
                need(
                    len(data) == visit
                    and int(r["phase"]) == home % 8
                    and int(r.get("read", 0)) == v
                    and idx[t][1] >= int(bound)
                )
                first.append((u, t, idx[t][1]))
            results.append(
                dict(
                    family=name,
                    circuit=r["circuit"],
                    port=u,
                    start=digit,
                    bound=bound,
                    first=int(winner),
                    seen=len(data),
                    required=visit,
                    remaining=visit - len(data),
                    valid_through=expiry if expiry < upto else upto - 1,
                    first_visit=data[0][0] if data else "",
                    first_trip=idx[data[0][0]][1] if data else "",
                    last_read=data[-1][4] if data else "",
                    visits_after=len(watch[p]) - len(data),
                    final=last[p] % 10,
                )
            )
        need(len(first) == int(expiry < upto))
        print(
            name,
            "first",
            first,
            "visited",
            sum(r["seen"] > 0 for r in results if r["family"] == name),
        )
    counts = []
    for u in SITES:
        p = u[:2]
        data = watch[p]
        events = [v for v in data if v[1:4] == u]
        counts.append(
            dict(
                heading=u,
                start=initial[p] % 10,
                finish=last[p] % 10,
                departures=len(data),
                heading_hits=len(events),
                first=events[0][0] if events else "",
                last=events[-1][0] if events else "",
                reads=" ".join(str(v[4]) for v in events),
                turn_changes=sum(v[4] in (0, 4) for v in events),
            )
        )
        print(u, len(events), len(data), counts[-1]["reads"][:50])
    if not live:
        save("junction-score.csv", results)
        save("watches.csv", counts)
    return results, counts


if __name__ == "__main__":
    audit("--live" in sys.argv)
