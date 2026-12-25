"""Replay exact inter-event histories. Times are completed moves since the blank start."""

from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import csv, struct, hashlib, sys, subprocess
from statistics import median
from collections import Counter
from observe import P, read, save, need

sys.path.insert(0, "report/witness")
import chain
from feeding import ix, home
from guards import colour

ROOT = Path("report")
SIZE = 20064


def integer(r):
    return {k: (v if k == "kind" else int(v)) for k, v in r.items()}


def catalog(folder):
    rows = [integer(r) for r in read(folder / "translated.csv")]
    ends = sorted(
        {r[k] for r in rows for k in ("after_open", "split", "exact_eight") if r[k]}
    )
    raw = (folder / "analogues.bin").read_bytes()
    need(len(raw) == len(ends) * 20072)
    frames = {
        u: (
            struct.unpack_from("<Q", raw, 20072 * j)[0],
            raw[20072 * j + 8 : 20072 * (j + 1)],
        )
        for j, u in enumerate(ends)
    }
    for i, r in enumerate(rows):
        if not r["switch"]:
            continue
        t, d = frames[r["after_open"]]
        f = bytearray(d)
        need(t == r["opening_home"] and t + len(home(f)) == r["after_open"])
        x, y, k = r["x"], r["y"], r["rotation"]
        a = ix(x, y)
        b = ix(x - (k == 1) + (k == 3), y - (k == 0) + (k == 2))
        need(f[a] == f[b] == r["paired"])
        p = x + (k == 1) - (k == 3), y + (k == 0) - (k == 2), k
        q = x - (k == 1) + (k == 3), y - (k == 0) + (k == 2), k
        need(colour(p, f) == colour(q, f) == colour(chain.HOME, f))
        end = r["split"] or r["through"]
        expected = None
        if r["split"]:
            u, z = frames[end]
            expected = bytearray(z)
            need(u == r["split_home"] and u + len(home(expected)) == end)
        yield i, r, bytes(f), a, b, k, end, expected


def inputs(trial):
    i, r, f, a, b, k, end, _ = trial
    return f"{r['after_open']} {end} {r['opening_rank'] + 1} {a} {b} {k}\n".encode() + f


def worker(trial):
    i, r, f, a, b, k, end, expected = trial
    arg = inputs(trial)
    digest = hashlib.sha256(Path("report/code/wait.cpp").read_bytes() + arg).hexdigest()
    out = Path("work/waits") / digest
    if not out.is_file():
        z = subprocess.run(
            ["nice", "-n", "18", "work/wait"], input=arg, capture_output=True
        )
        need(z.returncode == 0, i, z.stderr[:300], z.stdout[-128:])
        out.write_bytes(z.stdout)
    result = out.read_bytes()
    events = [integer(r) for r in csv.DictReader(result[:-SIZE].decode().splitlines())]
    if expected is not None:
        need(result[-SIZE:] == expected, i, "field")
    z = events.pop()
    need(
        z["kind"] == "end"
        and z["home"] == end
        and z["rank"] == (r["split_rank"] + 1 if r["split"] else r["trips"]),
        i,
        "end",
    )
    rank = r["opening_rank"]
    paired = 0
    finished = bool(r["split"])
    for j, q in enumerate(events):
        need(
            q["kind"] == "trip"
            and q["rank"] > rank
            and q["end"] > q["home"] >= r["after_open"]
        )
        rank = q["rank"]
        if q["mask"]:
            need((rank - r["opening_rank"] - paired) % 2 == 1, i, "phase", q)
        if q["mask"] == 3:
            paired += 1
        if q["mask"] in (1, 2):
            need(
                j + 1 == len(events)
                and rank == r["split_rank"]
                and q["home"] == r["split_home"]
                and q["up_a"] == r["up_a"]
                and q["up_b"] == r["up_b"]
            )
    before = events[:-1] if finished else events
    gap = z["rank"] - 1 - r["opening_rank"]
    if finished:
        need(events[-1]["mask"] in (1, 2) and (gap - paired) % 2 == 1)
        if gap > 1:
            need(
                before[-1]["rank"] == r["split_rank"] - 1
                and before[-1]["next_mask"] == events[-1]["mask"]
            )

    def gaps(acts):
        times = [r["opening_rank"]] + [q["rank"] for q in acts] + [z["rank"] - 1]
        return [b - a for a, b in zip(times, times[1:])]

    pair = [q for q in before if q["na"] or q["nb"]]
    switches = [q for q in before if q["changes"]]
    got = next((q["rank"] - r["opening_rank"] for q in before if q["mask"] == 3), 0)
    meta = dict(
        trial=i,
        x=r["x"],
        y=r["y"],
        rotation=k,
        port=r["port"],
        opening=r["opening_rank"],
        clock=r["after_open"],
        initial=r["paired"],
        radius=max(abs(r["x"]), r["y"]),
        complete=int(finished),
        gap=gap,
        physical=end - r["after_open"],
        touched=len(before),
        changed=len(switches),
        pair=len(pair),
        both=paired,
        down=sum(q["down"] for q in before),
        first_both=got,
        first_touch=gaps(before)[0],
        first_switch=gaps(switches)[0],
        first_pair=gaps(pair)[0],
        longest_gap=max(gaps(before)),
        longest_pair_gap=max(gaps(pair)),
        longest_switch_gap=max(gaps(switches)),
        transient=sum(q["transients"] > 0 for q in before),
        rejoined=sum(q["distinct"] for q in before),
        side=r["up_a"] - r["up_b"] if finished else 0,
    )
    for field in ["upper", "lower", "r1", "r2", "together", "mask"]:
        meta["start_" + field] = (events or [z])[0][field]
    return meta, [dict(trial=i, **q) for q in events]


def run(folder, name, check=False):
    trials = list(catalog(folder))
    items = []
    log = []
    Path("work/waits").mkdir(exist_ok=True)
    with ThreadPoolExecutor(max_workers=2) as pool:
        for meta, ev in pool.map(worker, trials):
            items.append(meta)
            log.extend(ev)
    for key, values in [("waits", items), ("encounters", log)]:
        if check:
            need([integer(r) for r in read(P / (name + key + ".csv"))] == values, key)
        else:
            save(name + key + ".csv", values)
    complete = [q for q in items if q["complete"]]
    print(name, len(trials), len(complete), "events", len(log))
    for k in [
        "gap",
        "touched",
        "changed",
        "pair",
        "both",
        "down",
        "transient",
        "rejoined",
        "start_together",
        "start_mask",
    ]:
        a = [q[k] for q in complete]
        print(k, min(a), median(a), max(a), a.count(0))
    return items, log


if __name__ == "__main__":
    new = "--new" in sys.argv
    run(
        P if new else ROOT / "reference",
        "new-" if new else "old-",
        "--check" in sys.argv,
    )
