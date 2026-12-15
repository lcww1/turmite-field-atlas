"""Geometry at the stop and translated steps from the first complete cycle."""

import csv, zlib, sys
from pathlib import Path
import numpy as np
import matplotlib as mpl

mpl.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.colors import LinearSegmentedColormap
from matplotlib.collections import LineCollection
from matplotlib.ticker import FuncFormatter
from collections import Counter
import exitproof as e

teal = "#007769"
ink = "#143D3A"
orange = "#b74c22"
muted = "#4e6560"
paper = "#f9faf6"
plt.rcParams.update(
    {
        "font.size": 10,
        "font.family": "DejaVu Sans",
        "text.color": ink,
        "axes.labelcolor": muted,
        "xtick.color": muted,
        "ytick.color": muted,
        "axes.edgecolor": "#bbcdc4",
        "axes.spines.top": False,
        "axes.spines.right": False,
        "axes.facecolor": paper,
        "figure.facecolor": paper,
        "axes.axisbelow": True,
    }
)
dest = Path(sys.argv[1])
dest.mkdir(exist_ok=True)
pixels = np.frombuffer(
    zlib.decompress((e.D / "occupancy.zlib").read_bytes()), dtype="<u2"
).reshape((e.height + 31) // 32, (e.width + 31) // 32)
assert pixels.sum() == e.A
trace = list(csv.DictReader(open(e.D / "approach-periods.csv")))[2:]
t0 = int(trace[0]["t"])
assert t0 == 3623949267463
p = np.array([[int(row[a]) for a in ("x", "y")] for row in trace])
v = np.array([8, -8])
assert np.array_equal(p[: e.P] + v, p[e.P :])
a = p[0]
first = np.vstack([p[: e.P], a + v])
block = first - a
assert tuple(a) == (1706, -13735)
assert len({tuple(z) for z in block[:-1]}) == 326
q, r = divmod(e.T - t0, e.P)
assert tuple(first[r] + q * v) == (e.x0, e.y0)
assert q == 2251 and r == 21
fig = plt.figure(figsize=(13, 7.12))


def text(x, y, txt, size=10, **kw):
    fig.text(x, y, txt, fontsize=size, **kw)


text(0.049, 0.944, "LRRLRLLR   /   BLANK START", 10, color=teal, weight="bold")
text(
    0.049,
    0.882,
    "A compact walk enters a highway after 3.624 trillion moves",
    22,
    fontfamily="DejaVu Serif",
)
text(
    0.049,
    0.831,
    "Positions start repeating at move 3,623,949,267,462. Heading and old colour agree from the next move.",
    11,
    color=muted,
)
for x, t in [
    (0.05, "The full visited set at detection"),
    (0.532, "Two periods from the first full repeat"),
]:
    text(x, 0.758, t, 13, weight="bold")
ax = fig.add_axes([0.068, 0.18, 0.40, 0.54])
cmap = LinearSegmentedColormap.from_list(
    "density", [paper, "#acccc1", "#548f82", "#00655c"]
)
extent = [
    e.lo - 0.5,
    e.lo + 32 * pixels.shape[1] - 0.5,
    e.bot - 0.5,
    e.bot + 32 * pixels.shape[0] - 0.5,
]
ax.imshow(
    pixels,
    extent=extent,
    origin="lower",
    interpolation="antialiased",
    cmap=cmap,
    vmin=0,
    vmax=1024,
    zorder=2,
)
ax.set_xlim(-17500, 25200)
ax.set_ylim(-34400, 15800)
ax.set_xticks([-10000, 0, 10000, 20000])
ax.set_yticks([-30000, -20000, -10000, 0, 10000])
fmt = FuncFormatter(
    lambda x, pos: (
        "0" if x == 0 else ("−" if x < 0 else "") + str(int(abs(x) // 1000)) + "k"
    )
)
ax.xaxis.set_major_formatter(fmt)
ax.yaxis.set_major_formatter(fmt)
ax.set_xlabel("East (cells)")
ax.set_ylabel("North (cells)")
ax.scatter([0], [0], marker="+", s=60, color="white", linewidths=1.6, zorder=4)
ax.annotate(
    "origin", (0, 0), xytext=(8, 5), textcoords="offset points", color="white", zorder=4
)
ax.plot([a[0], e.x0], [a[1], e.y0], color=orange, lw=2, zorder=5)
ax.scatter([a[0], e.x0], [a[1], e.y0], color=orange, s=36, zorder=6, edgecolors=paper)
for u, vv, s, x, y in [
    (a[0], a[1], "entry", -11600, -17500),
    (e.x0, e.y0, "detection", 1300, -30800),
]:
    ax.annotate(
        s,
        xy=(u, vv),
        xytext=(x, y),
        color=orange,
        arrowprops=dict(arrowstyle="-", color=orange, shrinkB=5),
        zorder=7,
    )
ax = fig.add_axes([0.541, 0.18, 0.408, 0.54])
ax.grid(color="#e0e7e1", zorder=0)
for i, colour, wd in [(0, teal, 1.55), (1, orange, 1.2)]:
    line = block + i * v
    # One segment per edge, independent of how often it is traversed.
    edges = Counter(tuple(sorted((tuple(z), tuple(b)))) for z, b in zip(line, line[1:]))
    assert len(edges) == 541
    ax.add_collection(
        LineCollection(
            list(edges), colors=colour, linewidths=wd, capstyle="round", zorder=i + 3
        )
    )
for j in range(3):
    x, y = j * v
    ax.scatter([x], [y], s=52, facecolor=ink, edgecolor="white", lw=1.2, zorder=6)
    if j < 2:
        ax.annotate(
            "",
            xy=(x + 8, y - 8),
            xytext=(x, y),
            arrowprops=dict(
                arrowstyle="->", lw=1.6, ls="--", color=ink, shrinkA=5, shrinkB=5
            ),
            zorder=5,
        )
ax.set_aspect("equal")
ax.set_xlim(-5, 33)
ax.set_ylim(-24, 11)
ax.set_xticks(range(0, 33, 8))
ax.set_yticks(range(-24, 9, 8))
ax.set_xlabel("East from entry (cells)")
ax.set_ylabel("North from entry (cells)")
text(0.534, 0.10, "●  First 1,580 moves", 10, color=teal, weight="bold")
text(0.715, 0.10, "●  Next 1,580 moves", 10, color=orange, weight="bold")
text(
    0.052,
    0.102,
    "Each shaded bin covers 32 × 32 sites. Darker means fuller.",
    9.3,
    color=muted,
)
text(
    0.052,
    0.058,
    "The orange segment spans 2,251 periods and 21 moves.",
    9.3,
    color=muted,
)
text(
    0.534,
    0.058,
    "Dots mark period boundaries. Each repeat adds 196 new sites.",
    9.3,
    color=muted,
)
fig.savefig(dest / "exit.png", dpi=180)
