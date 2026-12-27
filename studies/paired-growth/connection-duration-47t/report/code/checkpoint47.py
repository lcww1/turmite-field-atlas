"""Summarise the final physical interval. Never run a counterfactual on a live field."""

from guards import *


def audit(live=False):
    raw = list(records("report/raw/walk"))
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
    need(len(score)==101 and rec['clock']==47000000000000, 'interval end')
    gates=[r for r in read('report/raw/walk.focus') if r['tag']=='gate' and int(r['departure'])]
    need(len(gates)==rec['gates_departures'],'gate ledger',len(gates))
    print('gate departures',len(gates),'outward',sum(int(r['exit']) for r in gates))
    need(all(r['arc_same'] and r['arc_steps']==570 for r in score),'inspect changed reverse arc')
    import conditional, live as runner
    runner.FOLDER=Path('report/raw')
    tests=[]
    for r in ledgers:
        result,trace=conditional.test(board(r))
        need(all(result.values()),'conditional check',r['t'])
        tests.append(dict(clock=r['t'],**result))
    print('imposed trials',len(tests),'all matched')
    def table(key,rows):
        import sys
        if '--write' in sys.argv:save(key,rows)
        need(read(P/key)==[{k:str(v)for k,v in z.items()}for z in rows],key)
    table('checks47.csv',score)
    table('trials47.csv',tests)
    table('last-trace47.csv',trace)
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
        p = target / ("forty-seven-trillion." + ext)
        if p.exists():
            need(p.read_bytes() == data, "resume", ext)
        else:
            import sys
            need("--write" in sys.argv,"missing checkpoint")
            p.write_bytes(data)


if __name__ == "__main__":
    audit("--live" in sys.argv)
