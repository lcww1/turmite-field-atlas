from home_index import *


def step(pair):
    r, u = pair
    home = cuts(R, r)[0]
    line = (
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
    path = Path("work/reflection") / str(u["t"])
    if not path.exists():
        z = subprocess.run(
            ["nice", "-n", "16", "work/halves", r["src"]],
            input=line,
            text=True,
            capture_output=True,
        )
        if z.returncode:
            raise RuntimeError((line, z.returncode, z.stderr))
        path.write_text(z.stdout)
        print(z.stdout.strip(), flush=True)
    return path.read_text()


def go(live):
    Path("work/reflection").mkdir(exist_ok=True)
    tasks = {}
    with ThreadPoolExecutor(max_workers=int(os.getenv("REFLECT_JOBS", "4"))) as pool:
        while True:
            pairs, _ = dataset()
            for p in pairs:
                k = p[1]["t"]
                if k not in tasks:
                    tasks[k] = pool.submit(step, p)
            for x in tasks.values():
                if x.done():
                    x.result()
            if (
                not live
                or 31000000000000 in tasks
                or any(r["side"] > 152 for r in scans())
            ):
                break
            sleep(4)
        rows0 = [tasks[k].result() for k in sorted(tasks)]
    (P / "reflection.csv").write_text(
        "start,end,homes,upper,lower,downward,upward,longest_trip,max_cross_x,unpaired,below\n"
        + "".join(rows0)
    )


if __name__ == "__main__":
    go("--live" in sys.argv)
