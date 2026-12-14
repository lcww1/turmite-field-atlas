import csv, gzip, itertools
from pathlib import Path

here = Path(__file__).resolve().parent
data = (
    here.parent / "book/squares/data"
    if (here.parent / "book").is_dir()
    else here.parent / "squares/data"
)


def pictures():
    snapshots = []
    for line in (here.parent / "square.raw").read_text().splitlines():
        nums = list(map(int, line.split()))
        if len(nums) == 6:
            t, x, y, d, n, last = nums
            field = {}
            snapshots.append((t, (x, y, d), n, last, field))
        else:
            a, b, v = nums
            field[a, b] = v
    assert [len(t[4]) for t in snapshots] == [1276, 3884, 4400]
    t, (x, y, d), n, last, counts = snapshots[1]
    assert t == 124255940 and n == 10412132 and last == 124245760
    with gzip.open(data / "primary-start.gz", "rt") as f:
        orig = {(int(i), int(j)): int(v) for i, j, v in csv.reader(f)}
    assert orig == {z: k for z, k in counts.items() if k}
    old = dict(counts)
    w = "LRLLLLLLLLLLLLRL"
    with open(data / "primary-lap.csv") as f:
        for a in csv.DictReader(f):
            z = x, y
            assert [int(a[k]) for k in ("x", "y", "d", "raw")] == [
                x,
                y,
                d,
                old.get(z, 0),
            ]
            if int(a["elapsed"]) == 2012:
                break
            c = old.get(z, 0)
            old[z] = c + 1
            d = (d + (1 if w[c % 16] == "R" else -1)) % 4
            x += (0, 1, 0, -1)[d]
            y += (1, 0, -1, 0)[d]
    old.setdefault((x, y), 0)
    assert old == snapshots[-1][4]
    sets = [set(t[4]) for t in snapshots]
    assert sets[0] < sets[1] < sets[2]
    stages = ["Before expansion", "Induction base", "Two laps later"]
    out = '<figure><h3>One word, three moments at the same scale</h3><div class="triptych">'
    for i, (t, (x, y, d), n, last, field) in enumerate(snapshots):
        out += f'<div><strong>{stages[i]}</strong><span>{t:,} moves</span><svg role="img" aria-label="{len(field):,} visited cells" viewBox="0 0 76 76">'
        out += '<rect width="76" height="76" fill="#f1f5f3"/>'
        for k, colour in enumerate(["#203f57", "#25857c", "#c55224"][: i + 1]):
            cells = sorted((b, a) for a, b in sets[k] - (sets[k - 1] if k else set()))
            path = ""
            for y0, group in itertools.groupby(cells, key=lambda z: z[0]):
                xs = [x0 for v, x0 in group]
                for _, part in itertools.groupby(
                    enumerate(xs), key=lambda q: q[1] - q[0]
                ):
                    run = list(part)
                    path += f"M{run[0][1] + 38} {37 - y0}h{len(run)}v1h-{len(run)}Z"
            out += f'<path fill="{colour}" d="{path}"/>'
        out += f'<circle cx="{x + 38.5}" cy="{37.5 - y}" r="1.2" fill="#fff" stroke="#131c23" stroke-width=".5"/></svg>'
        out += f"<span>{len(field):,} sites</span></div>"
    return (
        out
        + """</div><figcaption>North is up. Each cell keeps the colour of the first panel in which it appears. Blue shows the first 100 million moves, green the additions up to the induction base, and orange the next 516 sites. The circle marks the head. A site stays visible even if its colour has returned to zero.</figcaption></figure>"""
    )


if __name__ == "__main__":
    (here / "square.html").write_text(pictures())
