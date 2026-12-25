"""Join per-block inlets without losing consecutive trips across a checkpoint.
A trip visiting a line more than once is a failure, never skipped.
"""

from walk21 import *


def analyse(limit=T1):
    sums = Counter()
    counts = Counter()
    witness = {}
    history = defaultdict(list)
    blocks = []
    expected = T0
    rank = 0

    def record(key, start, end, cross):
        if key not in witness or start < witness[key][0]:
            witness[key] = (start, end, int(cross))

    for f in sorted(Path("work/inlets").glob("*/ok")):
        z = list(map(int, f.read_text().split()))
        if z[5] > limit or z[0] != expected:
            break
        expected = z[5]
        need(z[-2] == rank, "rank")
        rank = z[-1]
        blocks.append(
            dict(start=z[0], stop=z[5], home=z[-4], next=z[-3], trips=z[-1] - z[-2])
        )
        seams = defaultdict(list)
        for row in csv.reader(f.with_name("seams").open()):
            a, b, j, *values = map(int, row)
            seams[a, b].append((j, *values))
        amount = 0
        for row in csv.reader(f.with_name("planes").open()):
            a, b, n, once, clean, *series = map(int, row)
            amount += 1
            sums[a, b, 0] += n
            sums[a, b, 1] += once
            sums[a, b, 2] += clean
            for i in range(14):
                m = i // 7
                k = i % 7 + 1
                key = (a, b, m, k)
                total, start, end = series[3 * i : 3 * i + 3]
                counts[key] += total
                if total:
                    record(key, start, end, False)
            old = history[a, b]
            if not n:
                continue
            events = seams[a, b]
            need(len(events) == min(n, 14), "seam")
            new = [r[1:] for r in events if r[0] < 7]
            both = old + new
            for j in range(len(old), len(both)):
                for k in range(2, 8):
                    if j + 1 - k < 0 or j + 1 - k >= len(old):
                        continue
                    window = both[j + 1 - k : j + 1]
                    u = window[0][2]
                    if any(
                        r[4] != 1
                        or r[2] != u + (2 if i == 6 else 0)
                        or r[3] != u - (3 if i == 6 else 1)
                        for i, r in enumerate(window)
                    ):
                        continue
                    for m in (0, 1):
                        if not m and window[-1][1] - window[0][1] != k - 1:
                            continue
                        key = (a, b, m, k)
                        counts[key] += 1
                        record(key, window[0][0], window[-1][0], True)
            history[a, b] = (old + [r[1:] for r in events])[-7:]
        need(amount == 151, "planes")
    stats = []
    first = []
    for a in (0, 1):
        for b in range(1, 76 + a):
            for m in (0, 1):
                vals = [counts[a, b, m, k] for k in range(1, 8)]
                need(
                    all(x >= y for x, y in zip(vals, vals[1:]))
                    and vals[0] == sums[a, b, 2],
                    "monotone",
                )
                stats.append(
                    dict(
                        side=("top", "east")[a],
                        line=b,
                        mode=("consecutive", "allow_silent")[m],
                        visits=sums[a, b, 0],
                        single=sums[a, b, 1],
                        **dict(
                            zip(
                                ["one", "two", "three", "four", "five", "six", "shift"],
                                vals,
                            )
                        ),
                    )
                )
                for k in range(1, 8):
                    if (a, b, m, k) in witness:
                        t, v, c = witness[a, b, m, k]
                        first.append(
                            dict(
                                side=("top", "east")[a],
                                line=b,
                                mode=m,
                                streak=k,
                                first_home=t,
                                last_home=v,
                                seam=c,
                            )
                        )
    save("cadence.csv", stats)
    save("cadence-first.csv", first)
    save("cadence-blocks.csv", blocks)
    print("through", expected, "completed trips", rank)
    for m in ("consecutive", "allow_silent"):
        a = [r for r in stats if r["mode"] == m]
        print(
            m,
            [
                sum(r[k] for r in a)
                for k in ["one", "two", "three", "four", "five", "six", "shift"]
            ],
            [(r["side"], r["line"], r["six"], r["shift"]) for r in a if r["six"]],
        )
    return stats, first


if __name__ == "__main__":
    analyse()
