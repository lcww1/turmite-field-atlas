"""Summarise the final physical interval. Never run a counterfactual on a live field."""

from guards import *


def audit(live=False):
    raw = list(scans())
    a, b, path = initial()
    need(
        not any(q["kind"] == "E" for q in raw),
        "use live.py to score an observed change first",
    )
    ledgers = [q for q in raw if q["kind"] in ("I", "C")]
    need(
        ledgers[0]["src"].read_bytes()[: seed()["len"]] == seed()["src"].read_bytes(),
        "original ledger",
    )
    route = set(p[:2] for p in path)
    tests = {
        "perimeter": ring(0),
        "reverse": route,
        "west": {(x, y) for x in (-56, -55) for y in range(76)},
        "gates": {(int(r["x"]), int(r["y"])) for r in read(I / "gates.csv")},
        "top": {z for z in b if z[1] >= 49},
        "east": {z for z in b if z[0] >= 50},
    }
    need(len(tests["gates"]) == 352 and len(tests["perimeter"]) == 564, "gates")
    score = []
    prev = b
    for k, q in enumerate(ledgers):
        f = board(q)
        t = q["t"]
        home, d = cuts(R, q)
        need(
            q["side"] == 152 and t == T0 + k * 10**10 and q["visited"] == SIZE,
            "interval",
        )
        need(all(f[p] >= v for p, v in prev.items()), "counts")
        need(all(d[x, y] == d[x, -1 - y] for x, y in d), "home reflection")
        rank = q["homes"] - int(t != home)
        need((home - ORIGIN) % 8 == 4 * (rank % 2), "phase")
        if t != home:
            need(home == q["last"], "home record")
        arc = reverse_arc(R, sprout(152), f)
        rec = dict(
            clock=t,
            pose=pose(q),
            last_home=home,
            rank=rank,
            home_departures=q["homes"],
            arc_steps=len(arc),
            arc_same=int(arc == path),
        )
        for name, cells in tests.items():
            rec[name + "_departures"] = sum(f.get(p, 0) - b.get(p, 0) for p in cells)
        for i in range(17):
            rec[f"layer_{i}"] = sum(f.get(p, 0) - b.get(p, 0) for p in ring(i))
        score.append(rec)
        prev = f
    print(
        len(score),
        "points",
        t,
        pose(q),
        home,
        rank,
        "arc",
        len(arc),
        all(s["arc_same"] for s in score),
        "departures",
        [(k, rec[k + "_departures"]) for k in tests],
        flush=True,
    )
    if live:
        return
    need(
        len(ledgers) == 101
        and t == T1
        and len(raw) == 101 + sum(q["kind"] == "A" for q in raw),
        "full",
    )
    need(
        (Path("report/raw/walk.bin").stat().st_size) == sum(r["len"] for r in raw),
        "length",
    )
    ref = read(P / "reflection.csv")
    blocks = read(P / "blocks.csv")
    scan = read(P / "cadence-blocks.csv")
    need(len(ref) == len(blocks) == len(scan) == 100, "replays")
    for k, (m, v, w) in enumerate(zip(ref, blocks, scan)):
        need(
            int(m["homes"])
            == int(v["home_departures"])
            == score[k + 1]["home_departures"] - score[k]["home_departures"],
            "departures",
        )
        need(
            int(m["upper"]) + int(m["lower"]) == 10**10
            and int(w["trips"]) == score[k + 1]["rank"] - score[k]["rank"],
            "range",
        )
    need(sum(int(m["upward"]) for m in ref) == rank, "boundary")
    need(
        len(read(P / "conditional.csv")) == 101
        and all(
            int(m[j]) == 1
            for m in read(P / "conditional.csv")
            for j in ("entry", "finish", "approach", "reads", "turns")
        ),
        "conditional trace",
    )
    gates = [
        m
        for m in read("report/raw/walk.focus")
        if m["tag"] == "gate" and int(m["departure"])
    ]
    need(len(gates) == rec["gates_departures"], "gate joins")
    print("gate events", len(gates), "outward", sum(int(v["exit"]) for v in gates))
    links = read("report/raw/walk.links")
    start = build(digitfield(cuts(R, seed())[1]), True, 27, [(-46, 7, 1)])
    need(
        sum(bool(int(r["kind"]) & 262144) for r in links)
        == sum(f[p] - b[p] for p in start["sites"]),
        "812-site coverage",
    )
    need(
        sum(bool(int(r["kind"]) & 524288) for r in links)
        == sum(f[p] - b[p] for p in tests["top"] | tests["east"]),
        "strip coverage",
    )
    limit = next(
        (
            int(r["t"])
            for r in links
            if int(r["kind"]) & 262144 and int(r["read"]) in (0, 4)
        ),
        T1,
    )
    visits = [r for r in links if int(r["kind"]) & 262144 and int(r["t"]) <= limit]
    first = read(P / "first-visits.csv") if (P / "first-visits.csv").exists() else []
    need(
        [
            (int(v["t"]), tuple(int(v[z]) for z in ("x", "y", "h")), int(v["read"]))
            for v in visits
        ]
        == [
            (int(v["clock"]), ast.literal_eval(v["pose"]), int(v["read"]))
            for v in first
        ],
        "first sequence",
    )
    save("checks.csv", score)
    target = Path("report/resume")
    target.mkdir(exist_ok=True)
    with q["src"].open("rb") as src:
        src.seek(q["off"])
        raw = src.read(q["len"])
    need(len(raw) == q["len"], "ledger")
    header = (
        " ".join(
            map(
                str,
                [q[j] for j in "t side x y h west east south north visited".split()]
                + [0, q["len"]],
            )
        )
        + "\n"
    )
    for ext, data in [("head", header.encode()), ("bin", raw)]:
        p = target / ("forty-three-trillion." + ext)
        if p.exists():
            need(p.read_bytes() == data, "resume", ext)
        else:
            p.write_bytes(data)


if __name__ == "__main__":
    audit("--live" in sys.argv)
