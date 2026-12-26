from guards import *
from concurrent.futures import ThreadPoolExecutor
import subprocess, time

ROOT = Path("work/scan")
HEADER = "start,end,marker_size,marker_radius,marker_writes,marker_toggles,marker_visits,centre_size,centre_radius,centre_writes,centre_toggles,centre_visits,western_size,western_radius,western_writes,western_toggles,western_visits,active"


def data(pref):
    return [q for q in records(pref) if q["kind"] in ("I", "C") and q["side"] == 152]


def history():
    return [
        next(
            Path("..").glob("access-" + str(i) + "T-*/report/raw/walk.csv")
        ).with_suffix("")
        for i in range(3, 24)
    ]


def do(rows, mode=0):
    base = ROOT / str(rows[-1]["t"])
    arg = "".join(
        " ".join(str(r[k]) for k in ("off", "t", "x", "y", "h")) + "\n" for r in rows
    )
    job = subprocess.run(
        [
            "nice",
            "-n",
            "13",
            "work/early-scan" if mode == 2 else "work/cycle_scan",
            rows[0]["src"],
            str(mode),
            base,
        ],
        text=True,
        input=arg,
        capture_output=True,
    )
    need(job.returncode == 0, base, job.stderr)
    results = [list(map(int, a.split(","))) for a in job.stdout.splitlines()]
    need(len(results) == len(rows) - 1, "coverage")
    if mode:
        base.with_suffix(".ok").write_text(job.stdout)
        print(
            "matched",
            results[0][:2],
            results[0][-1],
            base.with_suffix(".bin").stat().st_size // SIZE,
            flush=True,
        )
    return results


def prior():
    runs = []
    for f in history():
        a = data(f)
        r = do(a)
        print(
            a[0]["t"],
            a[-1]["t"],
            len(r),
            Counter(q[-1] for q in r),
            sum(q[6] for q in r),
            sum(q[11] for q in r),
            flush=True,
        )
        runs.extend(r)
    need(all(a[1] == b[0] for a, b in zip(runs, runs[1:])), "gap")
    (P / "earlier-blocks.csv").write_text(
        HEADER + "\n" + "".join(",".join(map(str, row)) + "\n" for row in runs)
    )
    print("summary", Counter(q[-1] for q in runs))


def batch(live=False, workers=3):
    ROOT.mkdir(parents=True, exist_ok=True)
    jobs = {}
    with ThreadPoolExecutor(max_workers=workers) as pool:
        while True:
            prefs = [Path("work/run/walk")] if live else history()
            for f in prefs:
                rows = data(f)
                for r, u in zip(rows, rows[1:]):
                    tag = u["t"]
                    if tag in jobs or (ROOT / (str(tag) + ".ok")).exists():
                        continue
                    jobs[tag] = pool.submit(do, [r, u], 1)
            for task in jobs.values():
                if task.done():
                    task.result()
            if not live or rows[-1]["t"] == T1 or any(r["side"] > 152 for r in scans()):
                break
            time.sleep(6)
    for task in jobs.values():
        task.result()


if __name__ == "__main__":
    if "--prior" in sys.argv:
        prior()
    elif "--old" in sys.argv:
        batch(False, int(sys.argv[-1]))
    else:
        batch(True)
