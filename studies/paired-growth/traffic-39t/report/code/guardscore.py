"""Score all registered approaches until the first switch. Observe later
visits separately without continuing to apply the old bounds."""

from guards import *


def check(live=False):
    actual = [v for v in read("work/run/walk.links") if int(v["kind"]) & 262144]
    end = next((int(v["t"]) for v in actual if int(v["read"]) in (0, 4)), T1)
    bounds = {
        ast.literal_eval(r["pose"]): r for r in read("report/reference/next-bounds.csv")
    }
    ranks = {}
    for path in sorted(Path("work/ordinal").glob("*/check")):
        for line in path.with_name("events").open():
            t, x, y, h, c, last, home, rank = map(int, line.split(","))
            if radius((x, y)) >= 27 and t <= end:
                ranks[t] = rank - 1
    results = []
    indexed = defaultdict(list)
    for v in actual:
        indexed[int(v["x"]), int(v["y"])].append(v)
    for row in read("report/reference/next-ports.csv"):
        p = tuple(int(row[k]) for k in ("x", "y", "h"))
        bound = int(bounds[p]["dynamic"])
        at = indexed[p[:2]]
        recorded = [v for v in at if int(v["t"]) <= end]
        for j, v in enumerate(recorded):
            need(
                int(v["h"]) == p[2] and int(v["read"]) == (int(row["digit"]) + j) % 10,
                "entry",
            )
            need(ranks[int(v["t"])] >= int(row["first"]) + j, "visit")
        need(len(recorded) <= int(row["visits"]), "ceiling")
        first = next((v for v in at if int(v["read"]) in (0, 4)), None)
        win = int(first and int(first["t"]) == end or 0)
        if win:
            need(
                ranks[end] >= bound
                and len(recorded) == int(row["visits"])
                and int(first["home"]) % 8 == int(row["phase"])
                and int(first["read"]) == int(row["switch"]),
                "score",
            )
        results.append(
            dict(
                pose=p,
                guard=row["guard"],
                bound=bound,
                need=row["visits"],
                registered_phase=row["phase"],
                registered_read=row["switch"],
                seen=len(recorded),
                first_rank=ranks[int(recorded[0]["t"])] if recorded else "",
                first=win,
                first_site_switch=int(first["t"]) if first else "",
                actual_heading=int(first["h"]) if first else "",
                read=int(first["read"]) if first else "",
                actual_phase=int(first["home"]) % 8 if first else "",
                later_same_site=len(at) - len(recorded),
            )
        )
    need(len(results) == 198 and sum(q["first"] for q in results) == int(end < T1), "table")
    watch = [(36, 6, 2), (-42, 1, 3), (48, 10, 2)]
    for q in results:
        if q["pose"] in watch:
            print(q)
    print(
        "seen before or at first",
        sum(bool(q["seen"]) for q in results),
        "out of",
        len(results),
    )
    if not live:
        save("guard-score.csv", results)


def western(live=False):
    ledger = list(scans())[-1]
    start = board(seed())
    end = board(ledger)
    prior = read("report/reference/layer11-sites.csv")
    sites = read("report/reference/western33.csv")
    need(len(prior)==len(sites)==76)
    for v,z in zip(prior,sites,strict=True):
        need((v["x"],v["y"],v["end_digit"])==(z["x"],z["y"],z["start"]))
        need((int(z["start"])+int(z["departures"]))%10==int(z["end"]))
    # The 37-trillion interval revisited this strip. Check its
    # transition as well as the earlier anchor before scoring this run.
    current = read("report/reference/western37.csv")
    for v, z in zip(sites,current,strict=True):
        need((v["x"],v["y"],v["end"])==(z["x"],z["y"],z["start"]))
        need((int(z["start"])+int(z["departures"]))%10==int(z["end"]))
    sites=current
    lookup = defaultdict(list)
    for v in read("work/run/walk.links"):
        if int(v["kind"]) & 1048576 and int(v["t"]) < ledger["t"]:
            lookup[int(v["x"]), int(v["y"])].append(v)
    out = []
    for row in sites:
        p = int(row["x"]), int(row["y"])
        a = start[p] % 10
        need(a == int(row["end"]))
        events = lookup.pop(p, [])
        need(end[p] - start[p] == len(events))
        for j, v in enumerate(events):
            c = (a + j) % 10
            need(int(v["read"]) == c and v["turn"] == R[c])
        changes = [v for v in events if v["read"] in ("4", "0")]
        out.append(
            dict(
                x=p[0],
                y=p[1],
                start=a,
                departures=len(events),
                first=events[0]["t"] if events else "",
                headings=" ".join(v["h"] for v in events),
                digits=" ".join(v["read"] for v in events),
                switches=len(changes),
                first_switch=changes[0]["t"] if changes else "",
                end=end[p] % 10,
            )
        )
    need(
        len(out) == 76
        and not lookup
        and Counter(x["start"] for x in out) == {8: 74, 0: 2}
    )
    for a in (0, 8):
        sub = [v for v in out if v["start"] == a]
        print(
            "at",
            a,
            len(sub),
            "sites hit",
            sum(bool(v["departures"]) for v in sub),
            "departures",
            sum(v["departures"] for v in sub),
            "switches",
            sum(v["switches"] for v in sub),
        )
    if not live:
        need(ledger["t"] == T1)
        save("western.csv", out)


if __name__ == "__main__":
    check("--live" in sys.argv)
    western("--live" in sys.argv)
