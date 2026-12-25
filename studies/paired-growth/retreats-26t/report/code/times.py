"""Generate the sparse chronological witness, preserving the input of every replay."""

from localclock import *
import subprocess
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256

root = Path("work/seven")
root.mkdir(exist_ok=True)


def active(pair):
    a, b = pair
    coords = "".join(f"{x} {y}\n" for x, y in SITES)
    params = (
        " ".join(str(r[k]) for r in (a, b) for k in ("off", "t", "x", "y", "h"))
        + "\n"
        + coords
    )
    f = root / str(b["t"])
    if not f.exists():
        resp = subprocess.run(
            ["nice", "-n", "16", "work/cellclock", a["src"]],
            input=params,
            text=True,
            capture_output=True,
        )
        need(resp.returncode == 0, b["t"], resp.stderr)
        f.write_text(resp.stdout)
        print("matched", a["t"], b["t"], len(resp.stdout.splitlines()), flush=True)
    rows = [list(map(int, l.split(","))) for l in f.read_text().splitlines()]
    for p, (n, _), (end, last) in zip(SITES, a["fields"], b["fields"]):
        q = [z for z in rows if tuple(z[2:4]) == p]
        need([z[5] for z in q] == list(range(n, end)))
        if q:
            need(q[-1][1] + 1 == last)
    return rows


def run():
    with ThreadPoolExecutor(max_workers=2) as pool:
        jobs = []
        cuts = []
        for a, b in histories(SITES):
            hot = a["fields"] != b["fields"]
            if hot:
                jobs.append(pool.submit(active, (a, b)))
            cuts.append(
                dict(
                    start=a["t"],
                    end=b["t"],
                    replay=int(hot),
                    **{f"n{x}_{y}": c for (x, y), (c, d) in zip(SITES, b["fields"])},
                )
            )
        events = [
            dict(zip("home t x y h count digit".split(), z))
            for job in jobs
            for z in job.result()
        ]
    save("local-blocks.csv", cuts)
    save("local-events.csv", events)
    print("through", cuts[-1]["end"], len(cuts), len(jobs), len(events))


if __name__ == "__main__":
    run()
