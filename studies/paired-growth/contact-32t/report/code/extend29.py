"""Additional follow-up. Require that every early prediction remains identical."""

from race29 import *
from score28 import row as score_row


def main(live):
    folder = Path("work/preview") if live else P
    dst = folder / "longer"
    dst.mkdir(parents=True, exist_ok=True)
    deadlines = {ident(r): r for r in read(folder / "windows.csv")}
    selected = {ident(r) for r in read(folder / "race.csv") if r["complete"] == "0"}
    todo, _ = trialset(live)
    tip = list(sim.scans())[-1]["t"] if live else sim.T1
    jobs = []
    for group, i, tr in todo:
        if (group, i) not in selected:
            continue
        r, source, ps = tr
        start = r["home"]
        end = min(start + 10**10, sim.T1)
        if end > tip or end - start <= 10**9:
            continue
        data = source.split(b"\n", 1)[1]
        arg = f"{start} {end}\n".encode() + data
        jobs.append((group, i, (r, arg, ps), tr))
    if not jobs:
        print("No extended windows available")
        return

    def worker(j):
        g, i, x, prior = j
        sim.FOLDER.mkdir(parents=True, exist_ok=True)
        run((i, x))
        extended = cache / cachekey(x)
        for tag in ["O", "S", "C"]:
            orig = cache / cachekey(prior) / tag
            if tag != "C" or orig.exists():
                need(orig.read_bytes() == (extended / tag).read_bytes())
        independent = sim.run(x)
        values = score_row((g, i, x))
        need(all(values[0][k] == v for k, v in independent.items()))
        w = deadlines[g, i]
        need(
            all(
                values[0][k] == int(w[k])
                for k in ["x", "y", "rotation", "home", "opening_rank", "after_open"]
            )
        )
        need(
            values[0]["through"] >= int(w["through"])
            and (not values[0]["split"] or values[0]["split"] > int(w["through"]))
        )
        return values

    with ThreadPoolExecutor(max_workers=2) as pool:
        rows = list(pool.map(worker, jobs))
    output(rows, dst, len(jobs), [j[:3] for j in jobs])
    report(dst)
    final = []
    for job in tasks(dst):
        r, w, frames, _ = job
        if r["complete"]:
            s, d = frames["S"]
            buf = fetch((s["clock"], d, [w["split"]]))[w["split"]]
            t, f = unpack(buf)
            need(t == w["split_home"] and t + len(home(f)) == w["split"])
            final.append(buf[8:])
        print(
            "Extended",
            r["group"],
            r["trial"],
            key(r),
            r["gap"] - r["elapsed"],
            r["side"],
            w["split"],
        )
    (dst / "solo.bin").write_bytes(b"".join(final))


if __name__ == "__main__":
    main("--live" in sys.argv)
