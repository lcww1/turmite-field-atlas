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
    need(a["t"] <= min(times) <= max(times) < b["t"] == a["t"] + 10**10)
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
            key = (a - 27 * 10**12) // 10**10
            need(all_times[key].setdefault(a, b) == b)

    for t, u, k, d in selected() if live else chain.frames():
        add(t, u, d)
    folder = Path("work/preview" if live else "report/data")
    rows = read(folder / "arcs.csv")
    raw = (folder / "arcs.bin").read_bytes()
    need(len(rows) * 20064 == len(raw))
    for i, r in enumerate(rows):
        add(int(r["home"]), int(r["end"]), bytearray(raw[i * 20064 : (i + 1) * 20064]))
    with ThreadPoolExecutor(max_workers=2) as pool:
        for x in pool.map(replay, sorted(all_times.items())):
            print(*x, flush=True)
