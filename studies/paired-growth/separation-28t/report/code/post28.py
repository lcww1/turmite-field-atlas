"""Descriptive follow-up after the first separation. No prediction uses these observations."""

from review28 import *
import csv
from arcs28 import poses


def explain(job):
    r, b, d, _ = job
    x, y, k = key(b)
    dx, dy = D[k]
    end = b["split"] or b["through"]
    p, q = poses(r)
    meta, events = waits.worker(
        (r["trial"], b, d, ix(x, y), ix(x - dx, y - dy), k, end, None)
    )
    t = r["reset_at"]
    after = [e for e in events if e["home"] >= t]
    moves = [e for e in after if e["changes"] or e["mask"]]
    old = fetch((t, job[3], [e["end"] for e in moves])) if moves else {}
    last = job[3]
    a, b = map(lambda z: waits.chain.ring(last, z), (p, q))
    need(q not in a)
    leaders = []
    for path in (a, b):
        count = Counter(u[:2] for u in path)
        scores = {
            v: 60 * traffic[ix(*v)] // predict.price(last[ix(*v)])
            for v, i in count.items()
            if i == 1
        }
        leaders.append(
            sorted(v for v, m in scores.items() if m == max(scores.values()))
        )
    first = [None, None]
    same = returns = time_together = 0
    rank = r["opening"] + r["elapsed"]
    origin = rank
    until = r["opening"] + r["gap"]
    for ev in moves:
        home = struct.unpack_from("<Q", old[ev["end"]])[0]
        prior = bytearray(old[ev["end"]][8:])
        need(home == ev["home"] and same == ev["together"])
        time_together += same * (ev["rank"] - rank)
        rank = ev["rank"]
        after_board = prior.copy()
        trip = waits.home(after_board)
        need(len(trip) + home == ev["end"])
        for i, u in enumerate((p, q)):
            old_path = waits.chain.ring(prior, u)
            new_path = waits.chain.ring(after_board, u)
            if first[i] is None and old_path != new_path:
                sites = sorted(
                    {
                        z[:2]
                        for z in old_path
                        if R[prior[ix(*z[:2])]] != R[after_board[ix(*z[:2])]]
                    }
                )
                need(sites)
                first[i] = (
                    rank - origin,
                    home,
                    len(old_path),
                    len(new_path),
                    int(bool(set(sites) & set(leaders[i]))),
                    sites,
                )
        if rank < until or not r["complete"]:
            returns += int(not same and ev["next_together"])
            same = ev["next_together"]
    time_together += same * (until - rank)
    if r["complete"]:
        need(not same)
    rec = {
        z: r[z]
        for z in [
            "group",
            "trial",
            "strict",
            "x",
            "y",
            "rotation",
            "matched",
            "reset_at",
            "new_call",
            "side",
            "complete",
        ]
    }
    rec.update(
        remaining=until - origin,
        reconnections=returns,
        trips_together=time_together,
        remaining_both=r["both"] - r["paired_to_reset"],
    )
    for i, tag in enumerate(("P", "Q")):
        rec[tag + "_leads"] = leaders[i]
        for k, v in zip(
            (
                "first_change",
                "home",
                "length",
                "new_length",
                "leader_flipped",
                "changed_sites",
            ),
            first[i] or [""] * 6,
        ):
            rec[tag + "_" + k] = v
    return rec


def inspect(folder):
    native = compute(folder)
    boards = {}
    with (folder / "frozen.bin").open("rb") as f:
        while line := f.readline():
            info = json.loads(line)
            d = f.read(20064)
            if info["stage"] == "S":
                boards[ident(info)] = d
    jobs = [(*job, boards[ident(job[0])]) for job in native if job[0]["reset"]]
    with ThreadPoolExecutor(max_workers=2) as pool:
        rows = list(pool.map(explain, jobs))
    for r in rows:
        print(
            r["group"],
            r["trial"],
            r["new_call"],
            r["side"],
            r["P_first_change"],
            r["Q_first_change"],
            r["reconnections"],
            r["trips_together"],
            r["remaining"],
        )
    if "--check" in sys.argv:
        verify(rows, folder / "follow-up.csv")
    else:
        with (folder / "follow-up.csv").open("w") as f:
            w = csv.DictWriter(f, fieldnames=rows[0], lineterminator="\n")
            w.writeheader()
            w.writerows(rows)


if __name__ == "__main__":
    inspect(Path("work/preview") if "--live" in sys.argv else P)
