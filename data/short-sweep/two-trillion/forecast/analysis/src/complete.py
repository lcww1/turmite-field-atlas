"""Continuation after positive highway screens. Requires the immutable physical stop."""

from pathlib import Path
import csv, subprocess, sys, io


def run(w):
    base = Path("work/live") / w
    out = Path("analysis/late")
    a, b = base.with_suffix(".done").read_text().splitlines()
    assert a.split()[0] == "verified_highway"
    t, n, width, height, x, y, d, lo, hi, bot, top = map(int, a.split()[1:])
    p, dx, dy = map(int, b.split())
    calc = subprocess.run(
        ["build/area", w, base.with_suffix(".zstblocks"), *b.split()],
        capture_output=True,
    )
    if calc.returncode:
        raise RuntimeError(calc.stderr)
    print(calc.stderr.decode().strip())
    (out / (w + ".area.csv")).write_bytes(calc.stdout)
    (out / (w + ".proof")).write_bytes(calc.stderr)
    trace = [
        list(map(int, r))
        for r in list(csv.reader(io.StringIO(calc.stdout.decode())))[1:]
    ]
    full = int((out / (w + ".row")).read_text().split(",")[6])
    original = [
        list(map(int, r)) for r in list(csv.reader((out / (w + ".csv")).open()))[1:]
    ]
    for i, x1, y1, d1, c1, a1 in trace:
        turns, phase = divmod(t + i - full, p)
        _, x0, y0, d0, c0 = original[phase]
        assert (x1, y1, d1, c1) == (x0 + turns * dx, y0 + turns * dy, d0, c0)

    def at(m):
        copies, phase = divmod(m - t, p)
        ranges = [(copies, trace[: phase + 1])]
        if copies:
            ranges.extend([(0, trace), (copies - 1, trace)])
        xs = [lo, hi]
        ys = [bot, top]
        for k, part in ranges:
            xs.extend(r[1] + dx * k for r in part)
            ys.extend(r[2] + dy * k for r in part)
        i, x, y, d, c, extra = trace[phase]
        return [
            m,
            n + copies * trace[-1][-1] + extra,
            max(xs) - min(xs) + 1,
            max(ys) - min(ys) + 1,
            x + copies * dx,
            y + copies * dy,
            d,
            min(xs),
            max(xs),
            min(ys),
            max(ys),
        ]

    assert at(t) == list(map(int, a.split()[1:]))
    cap = 2_000_000_000
    clocks = [
        int(r.split()[0])
        for r in (Path("depth/anchors") / w).read_text().splitlines()
        if int(r.split()[0]) > t
    ]
    endpoint = at(2*10**12)
    if endpoint[1] >= cap:
        i = t
        j = 2*10**12
        while j - i > 1:
            mid = (i + j) // 2
            if at(mid)[1] < cap:
                i = mid
            else:
                j = mid
        assert at(i)[1] == cap - 1 and at(j)[1] == cap
        print("Would reach the area limit at", j)
        if j not in clocks:
            clocks.append(j)
    with (out / (w + ".tail.csv")).open("w") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(
            "rule,moves,visited,width,height,x,y,heading,min_x,max_x,min_y,max_y,relation_to_guard".split(
                ","
            )
        )
        for m in sorted(clocks):
            vals = at(m)
            writer.writerow(
                [
                    w,
                    *vals,
                    "below" if vals[1] < cap else "at" if vals[1] == cap else "above",
                ]
            )
            print(w, *vals[:7])


for w in sys.argv[1:]:
    run(w)
