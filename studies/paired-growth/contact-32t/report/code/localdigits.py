from home_index import *
import time


def block(pair):
    r, u = pair
    start, end = (cuts(R, v)[0] for v in pair)
    i, j = (v["homes"] - int(v["t"] != k) for v, k in [(r, start), (u, end)])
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
                    start,
                    end,
                    i,
                    j,
                ],
            )
        )
        + "\n"
    )
    dest = Path("work/localdigits") / str(u["t"])
    dest.mkdir(exist_ok=True, parents=True)
    ok = dest / "ok"
    if ok.exists() and ok.read_text() == line:
        return
    begin = time.monotonic()
    z = subprocess.run(
        [
            "nice",
            "-n",
            "18",
            Path("work/localdigits-run").resolve(),
            r["src"].resolve(),
        ],
        cwd=dest,
        input=line,
        text=True,
        capture_output=True,
    )
    need(
        z.returncode == 0 and list(map(int, z.stdout.split())) == [i, j, start, end],
        z.returncode,
        z.stderr,
        line,
    )
    ok.write_text(line)
    print(u["t"], i, j, round(time.monotonic() - begin, 2), flush=True)


def main():
    tasks = {}
    with ThreadPoolExecutor(max_workers=int(os.getenv("DIGIT_JOBS", "3"))) as pool:
        while True:
            pairs, _ = dataset()
            for a, b in pairs:
                if b["t"] not in tasks:
                    tasks[b["t"]] = pool.submit(block, (a, b))
            for z in tasks.values():
                if z.done():
                    z.result()
            if (
                "--live" not in sys.argv
                or 32000000000000 in tasks
                or any(q["side"] > 152 for q in scans())
            ):
                break
            sleep(5)
        for z in tasks.values():
            z.result()


if __name__ == "__main__":
    main()
