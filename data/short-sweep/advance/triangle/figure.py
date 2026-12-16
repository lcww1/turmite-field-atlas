"""Reproduce the figure from a literal blank replay, with no file of images."""

from pathlib import Path
import csv
import numpy as np
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.colors import ListedColormap
from matplotlib.lines import Line2D
from events import clock

N = 60
east = 238 + 6 * N
board = np.zeros((2 * east + 18, east + 67), dtype=np.uint16)
x = y = 0
X, Y = 55, east + 10
h = 0
samples = []
tick = {clock(i): i for i in [0, N]}
for t in range(clock(N + 1)):
    if t in tick:
        n = tick[t]
        assert (x, y, h) == (238 + 6 * n, -239 - 6 * n, 1)
        v = np.where(board > 0, 1, 0)
        v[y + Y, x + X] = 1
        assert np.count_nonzero(v) == 66722 + 2991 * n + 36 * n * n
        samples.append(v)
    if t >= clock(N) or clock(0) <= t < clock(1):
        # Colour each departure by the axial or return pass.
        samples[-1][y + Y, x + X] = 2 if x >= 236 + 6 * n else 3
    c = int(board[y + Y, x + X])
    board[y + Y, x + X] = c + 1
    h = (h + (1 if c % 9 in (2, 4, 5) else -1)) % 4
    x += (0, 1, 0, -1)[h]
    y += (1, 0, -1, 0)[h]

ink = "#143347"
muted = "#405c6c"
gray = "#d8e3ea"
blue = "#235faa"
teal = "#007463"
rust = "#ad490c"
plt.rcParams.update(
    {
        "font.size": 11,
        "text.color": ink,
        "axes.labelcolor": muted,
        "xtick.color": muted,
        "ytick.color": muted,
        "svg.hashsalt": "nine",
        "svg.fonttype": "none",
    }
)
fig = plt.figure(figsize=(14.4, 7.2))
fig.text(
    0.05,
    0.912,
    "How a six-column block grows along three strips",
    fontsize=24,
    fontfamily="serif",
)
fig.text(
    0.05,
    0.854,
    "LLRLRRLLL from blank. Each block adds six columns to the east. Colour marks departure sites within that block.",
    fontsize=12,
    color=muted,
)
for left, n, v in [(0.037, 0, samples[0]), (0.280, N, samples[1])]:
    ax = fig.add_axes([left, 0.192, 0.218, 0.533])
    width = 238 + 6 * n
    bound = width + 15
    ax.imshow(
        v,
        origin="lower",
        interpolation="nearest",
        extent=[-0.5 - X, board.shape[1] - 0.5 - X, -0.5 - Y, board.shape[0] - 0.5 - Y],
        cmap=ListedColormap(["white", gray, blue, teal]),
        vmin=0,
        vmax=3,
    )
    ax.set_xlim(-55, bound + 7)
    ax.set_ylim(-bound, bound)
    s = 200 if n == 0 else 500
    ax.set_yticks([-s, 0, s])
    ax.set_xticks([0, s // 2, s])
    ax.plot(0, 0, marker="+", color=ink, ms=7, mew=1.25)
    ax.spines[:].set_visible(False)
    ax.tick_params(length=0, labelsize=10, pad=4)
    ax.set_title(f"Block {n}", fontweight="bold", fontsize=13, pad=14)
    ax.set_xlabel(f"{clock(n + 1) - clock(n):,} moves", labelpad=10, fontsize=11)
legends = [
    Line2D([], [], marker="s", ms=9, lw=0, color=c, label=l)
    for c, l in zip(
        [gray, blue, teal], ["Earlier visits", "Eastern columns", "Return passes"]
    )
]
fig.legend(
    handles=legends,
    loc="lower left",
    bbox_to_anchor=(0.052, 0.006),
    frameon=False,
    ncol=3,
    columnspacing=1.2,
    handletextpad=0.1,
    fontsize=10.5,
)
ax = fig.add_axes([0.565, 0.267, 0.395, 0.411])
ax.set_title(
    "Order of the 18 side records in block 4",
    loc="left",
    fontweight="bold",
    fontsize=13,
    pad=47,
)
with Path("events.csv").open() as fp:
    events = list(csv.DictReader(fp))
for idx, (side, col) in enumerate(zip(["north", "south", "east"], [teal, rust, blue])):
    y = [0]
    x = [0]
    for r in events:
        if r["next_record"] == side:
            y.append(y[-1] + 1)
            x.append((int(r["ends_at"]) + 4 * int(r["extra_end"])) / 1000)
    x.append(21.264)
    y.append(6)
    ax.step(x, y, where="post", lw=1.8, color=col)
    ax.plot(
        x[1:-1],
        y[1:-1],
        marker=["o", "s", "^"][idx],
        mec="white",
        mew=0.7,
        ms=7,
        lw=0,
        color=col,
        label=side.capitalize(),
    )
ax.grid(axis="y", color="#d3e0e7", lw=0.7)
ax.set_axisbelow(True)
ax.spines[:].set_visible(False)
ax.set_xlim(0, 21.6)
ax.set_xticks([0, 4, 8, 12, 16, 20])
ax.set_yticks(range(7))
ax.set_ylim(-0.2, 6.38)
ax.tick_params(length=0, pad=6)
ax.set_xlabel("Thousands of moves since block entry", labelpad=12)
ax.set_ylabel("Advance in cells", labelpad=12)
ax.legend(
    ncol=3,
    loc="lower left",
    bbox_to_anchor=(0, 0.984),
    frameon=False,
    handletextpad=0.25,
    columnspacing=1.5,
)
fig.text(
    0.565,
    0.068,
    "North moves first, then south, then east. The western edge",
    fontsize=11,
    color=muted,
)
fig.text(
    0.565,
    0.035,
    "stays at x = −43. The bounding-box fill tends to ½.",
    fontsize=11,
    color=muted,
)
fig.savefig("triangle.png", dpi=140)
fig.savefig("triangle.svg", metadata={"Date": None})
