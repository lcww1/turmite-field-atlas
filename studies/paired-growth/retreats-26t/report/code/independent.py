"""Check both physical ledgers around each retreat, plus both home boards."""

import subprocess, sys, hashlib, struct, csv
from observe import records, read, need, Path
from concurrent.futures import ThreadPoolExecutor

W = Path("report/witness")
BASE = Path("work/independent-replays")
BASE.mkdir(exist_ok=True)
live = "--live" in sys.argv
raw = "work/run/walk" if live else "report/raw/walk"


def replay(job):
    start, end = job
    grid = list(records(raw))
    j = (start - 25 * 10**12) // 10**10
    a, b = grid[j : j + 2]
    need(a["t"] < start < end < b["t"] == a["t"] + 10**10)
    params = (
        " ".join(str(r[k]) for r in (a, b) for k in ("t", "off", "x", "y", "h"))
        + f" {start} {end} {b['t']}\n"
    )
    sig = hashlib.sha256(
        Path("report/code/independent.cpp").read_bytes() + params.encode()
    ).hexdigest()
    path = BASE / sig
    if not path.exists():
        z = subprocess.run(
            ["nice", "-n", "15", "work/independent", a["src"]],
            input=params.encode(),
            capture_output=True,
            check=True,
        )
        need(len(z.stdout) == 40128)
        path.write_bytes(z.stdout)
    return job, path.read_bytes()


if __name__ == "__main__":
    if live:
        jobs = [(25310647906424, 25310647906788), (25760044104076, 25760044104224)]
    else:
        rows = read("report/data/translated.csv")
        ends = sorted(
            {
                int(r[k])
                for r in rows
                for k in ("after_open", "split", "exact_eight")
                if int(r[k])
            }
        )
        buf = (W / "analogues.bin").read_bytes()
        jobs = [
            (int(r["home"]), int(r["end"]))
            for r in read("report/data/analogues.csv")
            if r["failed"] == "1" and int(r["delta"]) > 0
        ]
        from translated import CIRCUIT
        from feeding import home
    with ThreadPoolExecutor(max_workers=2) as pool:
        for (t, u), data in pool.map(replay, jobs):
            if not live:
                j = ends.index(u) * 20072
                need(
                    t == struct.unpack_from("<Q", buf, j)[0]
                    and data[:20064] == buf[j + 8 : j + 20072]
                )
                d = bytearray(data[:20064])
                need(len(home(d)) == u - t and d == data[20064:])
            print(t, u, u - t, hashlib.sha256(data).hexdigest(), flush=True)
