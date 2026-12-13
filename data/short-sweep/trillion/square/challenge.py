"""Compare analytic clocks with an independent forward walk. Run from the workspace."""

from pathlib import Path

from query import A, T, area, clock, cx, cy, query, require

events = [
    list(map(int, l.split())) for l in Path("work/events").read_text().splitlines()
]
first = (3000 - 1) * 4
reference = events[first : first + 76]
n = 0
for k, e in enumerate(events[first:]):
    j, i = divmod(k, 76)
    m, depth, t, a, w, h, x, y, d, l, r, b, u = reference[i]
    require(e[0] == m + 19 * j and e[8] == d, "phase")
    ex = t + clock(j) - T + 76 * i * j
    av = a + area(j) - A + 38 * i * j
    expected = [
        ex,
        av,
        w + 38 * j,
        h + 38 * j,
        x + (19 if x >= cx + 38 else -19) * j,
        y + (19 if y >= cy + 38 else -19) * j,
        d,
        l - 19 * j,
        r + 19 * j,
        b - 19 * j,
        u + 19 * j,
    ]
    require(e[2:] == expected, "growth event", e, expected)
    n += int(j > 0)
print("Matched subsequent bounding extensions", n)
cuts = [
    list(map(int, l.split()))
    for l in Path("work/cuts").read_text().splitlines()
    if int(l.split()[0]) >= T
]
old = [
    list(map(int, l.split()))
    for l in Path("work/checks.txt").read_text().splitlines()
    if int(l.split()[0]) >= T
]
# Challenge both directions of both inserted strips, also before enlargement.
indices = list(range(0, len(cuts), 937)) + [len(cuts) - 1]
test = [cuts[i] for i in indices] + old
# A separate sample of simultaneous physical times in the full log.
ext = [
    list(map(int, l.split()))
    for l in Path("work/anchors").read_text().splitlines()
    if int(l.split()[0]) >= T
][::331]
for actual, pred in zip(test + ext, query([v[0] for v in test + ext])):
    require(
        tuple(actual[: 7 if len(actual) == 11 else 4])
        == pred[: 7 if len(actual) == 11 else 4],
        actual,
        pred,
    )
print(
    "Matched direct pose/area/box checks",
    len(test),
    "including old endpoint",
    old[-1][:7],
)
print("Matched extra archived area/box checks", len(ext))
