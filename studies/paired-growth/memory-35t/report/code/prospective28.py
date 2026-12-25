"""Ordered replay with stops at the forecast homes. No outcome is read
from the replay until the estimates have been put on disk and flushed."""

import os, time, subprocess, json, hashlib, sys, struct
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import translated as sim
import predict
import plan30
from observe import need, read, P, records, D
from guards import orbit
from feeding import ix
from collections import Counter

ROOT = Path("report")
LOCK = ROOT / "reference"
cache = Path("work/paused")
SCALE = 150036688885.75


def key(r):
    return tuple(int(r[k]) for k in ("x", "y", "rotation"))


previous = {key(r) for n in range(21, 34) for r in read(LOCK / (str(n) + ".csv"))}


def counts(p, n):
    v = [q for q, _ in struct.iter_unpack("<QQ", p.read_bytes())]
    need(len(v) == 20064 and sum(v) == n * 10**12)
    return v


past = counts(LOCK / "twenty-six-trillion.bin", 26)
now = counts(LOCK / "twenty-seven-trillion.bin", 27)
traffic = [v - u for u, v in zip(past, now, strict=True)]
need(min(traffic) >= 0 and sum(traffic) == 10**12)


def estimate(r, d):
    x, y, k = key(r)
    dx, dy = D[k]
    u = (x + dx, y + dy, k)
    v = (x - dx, y - dy, k)
    need(d[ix(x, y)] == d[ix(x - dx, y - dy)])
    a, b = map(lambda p: set(orbit(p, d)), (u, v))
    need(a == b or not a & b)

    def best(ring):
        occ = Counter(ix(*p[:2]) for p in ring)
        return max(
            traffic[i] * (60 // predict.price(d[i])) for i, c in occ.items() if c == 1
        )

    s = best(a | b)
    p, q = best(a), best(b)
    return dict(
        shared=int(a == b),
        score60=s,
        access=plan30.plan(a, b, d, traffic),
        upper60=p,
        lower60=q,
        call=(p > q) - (p < q),
        estimate=round(SCALE * 60 / s, 4) if s else None,
    )


def cachekey(trial):
    return hashlib.sha256(
        Path("report/code/pause.cpp").read_bytes()
        + Path(__file__).read_bytes()
        + trial[1]
    ).hexdigest()


def run(arg):
    i, trial = arg
    meta, source, poses = trial
    dest = cache / cachekey(trial)
    dest.mkdir(exist_ok=True, parents=True)
    if not (dest / "result").is_file():
        with subprocess.Popen(
            ["nice", "-n", "16", "work/pause"],
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
        ) as p:
            p.stdin.write(source)
            p.stdin.flush()
            phases = []
            while True:
                msg = p.stdout.readline()
                need(msg, i, "replay EOF")
                if msg[:1] not in (b"O", b"S", b"C"):
                    break
                tag, t, rank, same, matched = msg.decode().split()
                d = p.stdout.read(20064)
                need(len(d) == 20064 and max(d) < 10)
                forecast = estimate(meta, d)
                need(
                    forecast["shared"] == int(same)
                    and (
                        tag == "O"
                        and not phases
                        or tag == "S"
                        and phases == ["O"]
                        or tag == "C"
                        and phases in (["O"], ["O", "S"])
                    )
                )
                phases.append(tag)
                out = dict(
                    **meta,
                    stage=tag,
                    trial=i,
                    strict=int(key(meta) not in previous),
                    clock=int(t),
                    rank=int(rank),
                    matched=int(matched) if tag != "C" else None,
                    changed=int(matched) if tag == "C" else 0,
                    **forecast,
                )
                with (dest / tag).open("wb") as f:
                    f.write(json.dumps(out, sort_keys=True).encode() + b"\n" + d)
                    f.flush()
                    os.fsync(f.fileno())
                p.stdin.write(b"G")
                p.stdin.flush()
            need(not p.stdout.read() and p.wait() == 0)
            (dest / "result").write_bytes(msg)
    return int((dest / "S").exists())


def choices(lst):
    seen = set()
    for r in lst:
        if r["kind"] not in ("I", "C") or r["t"] >= sim.T1:
            continue
        for trial in sim.placements(r):
            k = key(trial[0])
            if k not in seen:
                seen.add(k)
                yield trial


def stream(live):
    n = 0
    seen = set()
    out = []
    count = 0
    with ThreadPoolExecutor(max_workers=2) as pool:
        while True:
            rows = list(sim.scans() if live else records("report/raw/walk"))
            rows=[r for r in rows if r["kind"]!="A"]
            for r in rows[n:-1]:
                if r["side"] != 152:
                    return
                batch = []
                for trial in choices([r]):
                    k = key(trial[0])
                    if k not in seen:
                        seen.add(k)
                        batch.append((len(seen) - 1, trial))
                count += sum(pool.map(run, batch))
                n += 1
                print(n, r["t"], len(seen), count, flush=True)
            if n >= 100 or not live:
                break
            time.sleep(5)


if __name__ == "__main__":
    stream("--live" in sys.argv)
