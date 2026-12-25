"""Optional full block replay, indexed by departure clock. Reuse only completed matching blocks."""

from concurrent.futures import ThreadPoolExecutor
from live import *
from time import sleep
import subprocess, os

DIR = Path("work/capture")


def dataset():
    rows = [r for r in scans() if r["kind"] in ("I", "C") and r["side"] == 152]
    jobs = list(zip(rows, rows[1:]))
    return jobs, []


def launch(pair, points):
    r, u = pair
    path = (Path("work/capture-detail") if points else DIR) / str(u["t"])
    path.mkdir(parents=True, exist_ok=True)
    home = cuts(R, r)[0]
    args = (
        " ".join(
            map(
                str,
                [
                    r["t"],
                    *pose(r),
                    r["off"],
                    u["t"],
                    *pose(u),
                    u["off"],
                    home,
                    r["homes"],
                    u["homes"],
                ],
            )
        )
        + "\n"
    )
    args += "".join(f"{x} {y}\n" for x, y in points)
    ok = path / "check"
    if ok.exists() and ok.read_text() == args:
        return
    sp = subprocess.run(
        ["nice", "-n", "15", Path("work/capture-run").resolve(), r["src"].resolve()],
        input=args,
        cwd=path,
        text=True,
        capture_output=True,
        check=True,
    )
    need(
        list(map(int, sp.stdout.split())) == [u["homes"], u["last"]],
        "home mismatch",
        u["t"],
    )
    ok.write_text(args)
    print("matched", u["t"], flush=True)


def run(live=False):
    running = {}
    with ThreadPoolExecutor(max_workers=int(os.getenv("CAPTURE_JOBS", "3"))) as pool:
        while True:
            jobs, pts = dataset()
            for a, b in jobs:
                if b["t"] not in running:
                    running[b["t"]] = pool.submit(launch, (a, b), pts)
            for job in running.values():
                if job.done():
                    job.result()
            if (
                not live
                or jobs
                and jobs[-1][1]["t"] == 26000000000000
                or any(r["side"] > 152 for r in scans())
            ):
                break
            sleep(5)
        for job in running.values():
            job.result()
    print("Blocks checked", len(running), flush=True)


def outer(q):
    return max(abs(q[0]), q[1], -1 - q[1]) >= 27


if __name__ == "__main__":
    run("--live" in sys.argv)
