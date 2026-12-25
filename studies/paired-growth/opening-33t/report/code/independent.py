"""Replay whole 10B blocks with a vector-based stepper. Check the raw
cell ledgers, ending pose, and every relevant home board on both sides."""

from circuit27 import selected, chain, W
from observe import records, read, need, Path
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import subprocess, sys

live = "--live" in sys.argv
raw = "work/run/walk" if live else "report/raw/walk"
cache = Path("work/independent-replays")
cache.mkdir(exist_ok=True)
grid = [r for r in records(raw) if r["kind"] in ("I", "C")]


def replay(chunk):
    n, times = chunk
    a, b = grid[n : n + 2]
    need(b["t"] == a["t"] + 10**10 and all(a["t"] <= t < b["t"] for t in times))
    params = " ".join(str(r[k]) for r in (a, b) for k in ("t", "off", "x", "y", "h"))
    arg = (
        params + " " + " ".join(map(str, sorted(times))) + " " + str(b["t"]) + "\n"
    ).encode()
    with Path(a["src"]).open("rb") as f:
        f.seek(a["off"])
        left = f.read(321024)
        f.seek(b["off"])
        right = f.read(321024)
    sig = sha256(
        Path("report/code/independent.cpp").read_bytes() + arg + left + right
    ).hexdigest()
    path = cache / sig
    if not path.exists():
        z = subprocess.run(
            ["nice", "-n", "18", "work/independent", a["src"]],
            input=arg,
            capture_output=True,
            check=True,
        )
        need(len(z.stdout) == len(times) * 20064)
        path.write_bytes(z.stdout)
    need(path.read_bytes() == b"".join(times[t] for t in sorted(times)))
    return a["t"], b["t"], len(times)


if __name__ == "__main__":
    all_times = defaultdict(dict)

    def add(t, u, d):
        end = d.copy()
        need(t + len(chain.home(end)) == u)
        for a, b in ((t, d), (u, end)):
            key = (a - 32 * 10**12) // 10**10
            need(all_times[key].setdefault(a, b) == b)

    for t, u, k, d in selected() if live else chain.frames():
        add(t, u, d)

    import json
    after=Path("report/reference/after-visit33.json")
    if after.exists():
        ref=json.loads(after.read_text())
        x=bytearray(map(int,ref["board"]))
        add(ref["home"],ref["home"]+len(chain.home(x.copy())),x)
    for case in (json.loads(Path("report/examples/approaches.json").read_text()) if Path("report/examples/approaches.json").exists() else []):
        add(case["start"],case["end"],bytearray(map(int,"".join(case["board"]))))
    guardroot=Path("work/outer-sample" if live else "report/witness")
    if not live or (guardroot/"guard-clocks.txt").is_file():
        from outer32 import sources
        for row,field in sources(live):
            add(int(row["home"]),int(row["next_home"]),bytearray(field))
    folder = Path("work/preview" if live else "report/data")
    rows = read(folder / "arcs.csv")
    raw = (folder / "arcs.bin").read_bytes()
    need(len(rows) * 20064 == len(raw))
    for i, r in enumerate(rows):
        add(int(r["home"]), int(r["end"]), bytearray(raw[i * 20064 : (i + 1) * 20064]))
    from race29 import frozen

    for name in ("frozen", "changed"):
        for m, d in frozen(folder / (name + ".bin")):
            t = m["clock"]
            n = (t - 32 * 10**12) // 10**10
            need(all_times[n].setdefault(t, d) == d)
    for fn, start, end in [
        ("contact", "visit_home", "visit_end"),
        ("before", "switch_home", "close"),
    ]:
        rs = [r for r in read(folder / "site-cases.csv") if r[start]]
        buf = (folder / ("site-" + fn + ".bin")).read_bytes()
        need(len(rs) * 20064 == len(buf))
        for i, r in enumerate(rs):
            if r["cohort"] == "earlier":
                continue
            add(int(r[start]), int(r[end]), bytearray(buf[i * 20064 : (i + 1) * 20064]))
    for prefix in ("", "control-"):
        if live and not (folder / (prefix + "race.csv")).exists():
            continue
        rows = [
            r for r in read(folder / (prefix + "race.csv")) if r["pre_split"] == "1"
        ]
        start = {
            int(r["end"]): int(r["home"])
            for r in read(folder / (prefix + "changes.csv"))
        }
        raw = (folder / (prefix + "first.bin")).read_bytes()
        need(len(rows) * 20064 == len(raw))
        for i, r in enumerate(rows):
            u = int(r["first_clock"])
            add(start[u], u, bytearray(raw[i * 20064 : (i + 1) * 20064]))
    if (folder / "triggers.csv").is_file():
        rows = read(folder / "triggers.csv")
        buf = (folder / "triggers.bin").read_bytes()
        need(len(buf) == len(rows) * 20064)
        for i, r in enumerate(rows):
            add(
                int(r["home"]),
                int(r["end"]),
                bytearray(buf[i * 20064 : (i + 1) * 20064]),
            )
    more = folder / "longer"
    if (more / "solo.bin").is_file():
        for meta, src in [("race", "first"), ("windows", "solo")]:
            rows = [
                r
                for r in read(more / (meta + ".csv"))
                if int(r["pre_split"] if meta == "race" else r["split"])
            ]
            buf = (more / (src + ".bin")).read_bytes()
            need(len(rows) * 20064 == len(buf))
            start = {int(r["end"]): int(r["home"]) for r in read(more / "changes.csv")}
            for i, r in enumerate(rows):
                u = int(r["first_clock"] if meta == "race" else r["split"])
                add(
                    start[u] if meta == "race" else int(r["split_home"]),
                    u,
                    bytearray(buf[i * 20064 : (i + 1) * 20064]),
                )
    end = len(grid) - 1
    if live:
        end = min(end, len(list(Path("work/dense-ready").glob("[0-9]" * 14))))
    for i in range(end):
        all_times[i]
    if not live:
        need(set(all_times) == set(range(100)))
    with ThreadPoolExecutor(max_workers=3) as pool:
        for x in pool.map(replay, [(i, all_times[i]) for i in range(end)]):
            print(*x, flush=True)
