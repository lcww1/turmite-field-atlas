"""Classify measured runs without assuming a particular strip or template."""

from longruns import *


def classify(trips):
    entry = []
    down = []
    for tr in trips:
        entry.append([x for x, y, h, c in tr if (y, h) == (4, 0)])
        down.append([x for x, y, h, c in tr if (y, h) == (3, 2)])
    need(all(len(a) == len(b) for a, b in zip(entry, down, strict=True)))
    proper = one = nonempty = 0
    for j, (a, b) in enumerate(zip(entry, down, strict=True)):
        if a and j == nonempty:
            nonempty += 1
        if len(a) == 1 and j == one:
            one += 1
        west = -3 if j < 6 else -5
        allowed = {west, west - 2} if j in (5, 11) else {west}
        if j == proper and a == [-2 if j < 6 else 0] and b[0] in allowed:
            proper += 1
    return dict(
        any_prefix=nonempty,
        single_prefix=one,
        specified_prefix=proper,
        excursions=sum(map(len, entry)),
        maximum=max(map(len, entry)),
        contacts=" ".join(
            (",".join(f"{x}/{y}" for x, y in zip(a, b, strict=True)) or "-")
            for a, b in zip(entry, down, strict=True)
        ),
    )


def check(live):
    rows = []
    for b in sorted(Path("work/backruns").glob("*/ok")):
        data = b.with_name("homes.bin").read_bytes()
        for row in csv.reader(b.with_name("starts").open()):
            t, i, stop, off = map(int, row)
            f = bytearray(data[off : off + SIZE])
            trips, start, v, delay = pairs.replay(f)
            need(t + sum(map(len, trips)) == stop)
            rows.append(dict(first=t, rank=i, after=stop, **classify(trips)))
    # Backward replays emit starts in reverse order within each block.
    rows.sort(key=lambda r: r["first"])
    if not live:
        other = read(P / "twelve.csv")
        need(
            all(
                all(str(a[k]) == b[k] for k in ("first", "rank", "after"))
                for a, b in zip(rows, other, strict=True)
            )
        )
        save("observed.csv", rows)
    print(len(rows), "runs")
    for key in ("any_prefix", "single_prefix", "specified_prefix"):
        print(key, sorted(Counter(q[key] for q in rows).items()))
    print("Touched height four", sum(q["excursions"] > 0 for q in rows))


if __name__ == "__main__":
    check("--live" in sys.argv)
