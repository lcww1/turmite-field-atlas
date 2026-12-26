"""Reconstruct all frozen predictions and score only after release of the pause.
Live mode populates independent replay caches and writes to work/preview only."""

import dense, arcs28, waits
from prospective28 import *
from history27 import fetch
from observe import save
from statistics import median
from collections import defaultdict
import csv


def trialset(live):
    main = list(choices(list(sim.scans() if live else records("report/raw/walk"))[:-1]))
    keys = set(map(lambda a: key(a[0]), main))
    seen = set(previous)
    other = []
    for t in range(dense.FIRST, sim.T1, 10**10):
        if live and not Path("work/dense-ready", str(t)).exists():
            break
        for q in dense.triallist(t):
            k = key(q[0])
            if k in seen:
                continue
            seen.add(k)
            other.append(q)
    todo = []
    for name, source in [("main", main), ("extra", other)]:
        for i, tr in enumerate(source):
            path = cache / cachekey(tr)
            if live and not (path / "result").exists():
                continue
            if name == "extra" and key(tr[0]) in keys:
                continue
            todo.append((name, i, tr))
    return todo, len(other)


def stage(dest, tag, i, r):
    with (dest / tag).open("rb") as src:
        info = json.loads(src.readline())
        d = src.read()
    need(
        len(d) == 20064 and max(d) < 10 and info["stage"] == tag and i == info["trial"]
    )
    need(key(info) == key(r) and info["strict"] == int(key(r) not in previous))
    need(all(info[k] == v for k, v in estimate(r, d).items()))
    return info, d


def row(case):
    name, i, tr = case
    r0, arg, poses = tr
    path = cache / cachekey(tr)
    vals = dict(
        zip(
            sim.FIELDS + sim.TAIL,
            map(int, (path / "result").read_text().split()),
            strict=True,
        )
    )
    r = r0 | vals
    j = r["site"]
    point = (j % 132 - 55, j // 132 - 76, r["heading"])
    r["port"] = poses.index(sim.opposite(point)) if r["switch"] else -1
    strict = int(key(r) not in previous)
    base = dict(group=name, trial=i, strict=strict)
    exposure = base | r
    if not r["switch"]:
        need(not (path / "O").exists() and not r["split"])
        return exposure, None, None, None, None, None
    o, d = stage(path, "O", i, r)
    need(o["clock"] == r["after_open"] and o["rank"] == r["opening_rank"])
    need(
        r["switch_phase"] == r["opening_home"] % 8
        and r["opening_home"] <= r["switch"] < r["after_open"]
    )
    x, y, k = key(r)
    dx, dy = D[k]
    a = ix(x, y)
    b = ix(x - dx, y - dy)
    need(d[a] == d[b] == r["paired"])
    p, q = arcs28.poses(r)
    need(waits.colour(p, d) == waits.colour(q, d) == waits.colour(waits.chain.HOME, d))
    end = r["split"] or r["through"]
    meta, events = waits.worker((i, r, d, a, b, k, end, None))
    need(meta["start_together"] == o["shared"])
    reset = None
    record = None
    buf = None
    sbuf = None
    if o["shared"]:
        reset = next((m for m in events if not m["next_together"]), None)
        if r["split"]:
            need(reset is not None and reset["rank"] < r["split_rank"])
    need(bool(reset) == (path / "S").is_file())
    if reset:
        s, f = stage(path, "S", i, r)
        need(
            s["rank"] == reset["rank"]
            and s["clock"] == reset["end"]
            and not s["shared"]
            and reset["together"]
        )
        need(s["matched"] == int(reset["mask"] == 3) and reset["mask"] in (0, 3))
        chunk = fetch((o["clock"], d, [s["clock"]]))[s["clock"]]
        t = struct.unpack_from("<Q", chunk)[0]
        before = bytearray(chunk[8:])
        need(
            t == reset["home"]
            and t + len(waits.home(before)) == s["clock"]
            and before == f
        )
        buf = chunk[8:]
        record = arcs28.trace(
            base
            | dict(x=x, y=y, rotation=k, home=t, end=s["clock"], matched=s["matched"]),
            bytearray(buf),
        )
        sbuf = (s, f)
    data = (
        base
        | meta
        | dict(
            score60=o["score60"],
            estimate=o["estimate"],
            call=o["call"],
            reset=int(bool(reset)),
            reset_at=s["clock"] if reset else 0,
            elapsed=s["rank"] - o["rank"] if reset else 0,
            matched=s["matched"] if reset else "",
            recomputed=s["estimate"] if reset else None,
            new_call=s["call"] if reset else 0,
        )
    )
    need(data["gap"] >= data["elapsed"])
    until = sum(m["mask"] == 3 for m in events if reset and m["rank"] <= reset["rank"])
    data["paired_to_reset"] = until if reset else ""
    if reset:
        need((data["elapsed"] - until) % 2 == 0)
        if data["complete"]:
            left = data["gap"] - data["elapsed"]
            need((left - (data["both"] - until)) % 2 == 1)
    return exposure, data, record, buf, (o, d), sbuf


def comparison(r):
    if not r["reset"]:
        return None
    gap = r["gap"]
    left = gap - r["elapsed"]
    done = r["complete"]

    def factor(v):
        return max(v / left, left / v) if done and v else ""

    old, new = r["estimate"], r["recomputed"]
    both = bool(done and old and new)
    return dict(
        group=r["group"],
        trial=r["trial"],
        strict=r["strict"],
        x=r["x"],
        y=r["y"],
        rotation=r["rotation"],
        spent=r["elapsed"],
        remaining=left,
        complete=done,
        old=old,
        new=new,
        old_factor=factor(old),
        new_factor=factor(new),
        improved=(int(factor(new) < factor(old)) - int(factor(new) > factor(old)))
        if both
        else "",
        matched=r["matched"],
        predicted=r["new_call"],
        actual=r["side"],
    )


def stats(label, placements, data):
    complete = [q for q in data if q["complete"]]
    calls = [q for q in complete if q["call"]]
    v, w, t = predict.concord(
        [q | dict(reverse=-q["score60"]) for q in data], "reverse"
    )
    comp = [comparison(r) for r in data if r["reset"]]
    used = [r for r in comp if r["improved"] != ""]
    available = [r for r in comp if r["predicted"] and r["complete"]]

    def med(a):
        return median(a) if a else ""

    return dict(
        sample=label,
        placements=len(placements),
        homes=len({q["home"] for q in placements}),
        switches=len(data),
        splits=len(complete),
        pairwise=v + w + t,
        wins=v,
        loss=w,
        ties=t,
        concordance=(v + t / 2) / (v + w + t) if v + w + t else "",
        calls=len(calls),
        correct=sum(r["call"] == r["side"] for r in calls),
        shared=sum(r["start_together"] for r in data),
        separated=len(comp),
        joint=sum(r["matched"] for r in comp),
        completed=sum(r["complete"] for r in comp),
        scored=len(used),
        better=sum(r["improved"] == 1 for r in used),
        same=sum(r["improved"] == 0 for r in used),
        worse=sum(r["improved"] == -1 for r in used),
        fixed_median=med([r["old_factor"] for r in used]),
        updated_median=med([r["new_factor"] for r in used]),
        calls_after=len(available),
        correct_after=sum(q["actual"] == q["predicted"] for q in available),
        within_two=sum(r["new_factor"] <= 2 for r in used),
    )


def table(sub, q):
    tests = [
        ("primary", lambda r: r["group"] == "main" and r["strict"]),
        ("all", lambda r: r["group"] == "main"),
        ("extra", lambda r: r["group"] == "extra"),
    ]
    return [
        stats(label, list(filter(f, sub)), list(filter(f, q))) for label, f in tests
    ]


def output(samples, target, raw, raw_trials):
    target.mkdir(exist_ok=True, parents=True)

    def store(f, r):
        if not r:
            if f in ("arcs.csv","separations.csv"):
                (target/f).write_bytes((Path("report/reference/headers")/f).read_bytes())
            return
        with (target / f).open("w") as handle:
            w = csv.DictWriter(handle, fieldnames=r[0], lineterminator="\n")
            w.writeheader()
            w.writerows(r)

    trial = [r[0] for r in samples]
    data = [r[1] for r in samples if r[1]]
    summary = table(trial, data)
    print("extra before exclusion", raw)
    store("windows.csv", trial)
    store("waits.csv", data)
    store("forecast.csv", summary)
    store("separations.csv", [comparison(r) for r in data if r["reset"]])
    store("arcs.csv", [r[2] for r in samples if r[2]])
    (target / "arcs.bin").write_bytes(b"".join(r[3] for r in samples if r[3]))
    with (target / "changed.bin").open("wb") as f:
        for name,i,tr in raw_trials:
            dest=cache / cachekey(tr)
            if (dest/"C").exists():
                info,d=stage(dest,"C",i,tr[0])
                need((dest/"O").exists())
                f.write(json.dumps(info|dict(group=name),sort_keys=True).encode()+b"\n"+d)
    with (target / "frozen.bin").open("wb") as f:
        for row in samples:
            for entry in row[4:]:
                if entry:
                    info, d = entry
                    f.write(
                        json.dumps(
                            info | dict(group=row[0]["group"]), sort_keys=True
                        ).encode()
                        + b"\n"
                        + d
                    )
    for r in summary:
        print(
            r["sample"],
            r["placements"],
            r["switches"],
            r["shared"],
            r["separated"],
            r["completed"],
            r["better"],
            r["worse"],
        )


def main(live):
    todo, n = trialset(live)
    Path("work/waits").mkdir(exist_ok=True)
    with ThreadPoolExecutor(max_workers=2) as pool:
        out = list(pool.map(row, todo))
    output(out, Path("work/preview") if live else P, n, todo)


if __name__ == "__main__":
    main("--live" in sys.argv)
