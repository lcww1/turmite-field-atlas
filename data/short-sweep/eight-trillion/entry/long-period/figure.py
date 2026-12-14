"""Build the measured competitor figure directly from the standalone replay."""

from verify import witnesses, p, dx, dy, word, mid, side, here
import matplotlib as mpl

mpl.use("Agg")
import numpy as np
import matplotlib.pyplot as plt
import matplotlib.colors as colors
import matplotlib.patheffects as effects

r, b, events = witnesses()
ink = "#182f40"
gray = "#435d70"
muted = "#94a8b5"
teal = "#00776d"
orange = "#cf501b"
violet = "#584e98"
grid = "#d3dfe2"
paper = "#f7fafa"
mpl.rcParams.update(
    {
        "font.size": 10,
        "font.family": "DejaVu Sans",
        "text.color": ink,
        "xtick.color": gray,
        "ytick.color": gray,
        "axes.labelcolor": gray,
    }
)
fig = plt.figure(figsize=(12.8, 8.45), dpi=150, facecolor="white")


def label(x, y, s, size=10, colour=ink, bold=False):
    fig.text(
        x,
        y,
        s,
        fontsize=size,
        color=colour,
        weight="bold" if bold else "regular",
        va="center",
    )


def style(ax):
    ax.tick_params(length=0, pad=4, labelsize=9)
    for a in ax.spines.values():
        a.set_edgecolor(grid)
    ax.set_facecolor(paper)


label(0.048, 0.953, "A competing highway takes 197,076 moves per period", 21, bold=True)
label(
    0.049,
    0.903,
    "Trial 21-3     ·     " + word + "     ·     Number 29,851,119,796",
    11,
    gray,
)
label(
    0.049,
    0.852,
    "The repeating path begins at move 23,377,535. The heading and read colour agree from the next move.",
    11.2,
    gray,
)
left = 0.079
right = 0.577
label(left, 0.784, "Two successive periods", 14, bold=True)
label(right, 0.784, "Progress along the highway", 14, bold=True)
ax = fig.add_axes([left, 0.154, 0.396, 0.396 * 12.8 / 8.45])
style(ax)
U = np.array(events, dtype=int)
X, Y = U[:, 0], U[:, 1]
lowx = -800
lowy = -282
width = 1080
pre = np.frombuffer(b, dtype=np.uint8).reshape(side, side)[
    mid + lowy : mid + lowy + width, mid + lowx : mid + lowx + width
]
assert int((pre != 0).sum()) == r["area_at_full"]
image = (pre > 0).astype(int)
image[Y - lowy, X - lowx] = 2
x2 = X + dx - lowx
y2 = Y + dy - lowy
image[y2, x2] = np.where(image[y2, x2] == 2, 4, 3)
cmap = colors.ListedColormap([paper, muted, teal, orange, violet])
ax.imshow(
    image,
    origin="lower",
    extent=(lowx - 0.5, lowx + width - 0.5, lowy - 0.5, lowy + width - 0.5),
    cmap=cmap,
    vmin=0,
    vmax=4,
    interpolation="nearest",
)
ax.set_xticks([-750, -500, -250, 0, 250])
ax.set_yticks([-250, 0, 250, 500, 750])
ax.set_xlabel("East (lattice cells)")
ax.set_ylabel("North (lattice cells)")
ax.plot(0, 0, marker="+", ms=8, color=ink)
outline = [effects.withStroke(linewidth=3, foreground="white")]
ax.annotate(
    "origin",
    xy=(0, 0),
    xytext=(9, -3),
    textcoords="offset points",
    fontsize=9,
    weight="bold",
    color=ink,
    path_effects=outline,
)
for k in range(3):
    a, c = X[0] + k * dx, Y[0] + k * dy
    ax.plot(a, c, "o", ms=6, mec="white", mfc=ink, mew=1.3, zorder=5)
    ax.annotate(
        ("Start", "After 1 period", "After 2 periods")[k],
        xy=(a, c),
        xytext=(a + 89, c + 106),
        fontsize=9.6,
        weight="bold",
        color=ink,
        arrowprops=dict(arrowstyle="-", lw=1, color=gray),
        path_effects=outline,
    )
ax.text(0.04, 0.259, "Sites departed", weight="bold", transform=ax.transAxes)
for j, (col, name) in enumerate(
    [
        (muted, "Before the first copy"),
        (teal, "First copy"),
        (orange, "Second copy"),
        (violet, "Both copies"),
    ]
):
    h = 0.206 - j * 0.049
    ax.plot(0.052, h, marker="s", ms=8, mec="none", mfc=col, transform=ax.transAxes)
    ax.text(0.083, h, name, fontsize=9.5, va="center", transform=ax.transAxes)
progress = (Y - X - (Y[0] - X[0])) / 2
progress = np.r_[progress, 192]
k = int(np.argmax(progress))
assert k == 196013 and progress[k] == 362.5
ax = fig.add_axes([right, 0.507, 0.376, 0.245])
style(ax)
ax.set_ylim(-12, 388)
ax.set_xlim(0, 203500)
ax.axhline(192, color=orange, ls=(0, (4, 2)), lw=1)
ax.plot(np.arange(p + 1), progress, color=teal, lw=0.7)
ax.plot(k, progress[k], "o", ms=4, color=teal)
ax.plot(p, 192, "o", ms=5, color=orange)
ax.text(8000, 346, "Peak 362.5 at move 196,013", fontsize=10, weight="bold", color=teal)
ax.text(99000, 149, "Ends at 192", fontsize=10, weight="bold", color=orange)
ax.set_yticks([0, 100, 192, 300])
ax.set_xticks([0, 50000, 100000, 150000, p], ["0", "50k", "100k", "150k", "197,076"])
ax.set_xlabel("Moves since the start of this period")
ax.set_ylabel("Diagonal displacement")
label(
    right,
    0.402,
    "One unit is a step west plus a step north, projected along the strip.",
    9.3,
    gray,
)
label(right, 0.351, "Departures per site on the settled strip", 13, bold=True)
heat = np.zeros((int((X + Y).max() - (X + Y).min() + 1), 192), dtype=int)
np.add.at(heat, (X + Y - (X + Y).min(), ((Y - X - Y[0] + X[0]) // 2) % 192), 1)
assert heat.sum() == p and (heat > 0).sum() == 25632 and heat.max() == 16
ax = fig.add_axes([right, 0.173, 0.376, 0.146])
style(ax)
cmap = colors.LinearSegmentedColormap.from_list(
    "count", [paper, "#99d9c4", "#138981", "#2f4773", violet]
)
im = ax.imshow(
    heat,
    origin="lower",
    cmap=cmap,
    vmin=0,
    vmax=16,
    interpolation="nearest",
    aspect="auto",
    extent=(0, 192, -36.5, 98.5),
)
ax.set_xticks([0, 48, 96, 144, 192])
ax.set_yticks([-36, 0, 54, 98])
ax.set_ylabel("East + north")
ax.set_xlabel("Diagonal position modulo 192")
bar = fig.colorbar(im, cax=fig.add_axes([0.961, 0.173, 0.009, 0.146]), ticks=[0, 8, 16])
bar.ax.tick_params(labelsize=8.5, length=0)
bar.outline.set_edgecolor(grid)
label(
    0.049,
    0.046,
    "Each copy moves 192 sites west and 192 sites north. The 25,632 site classes are counted up to this displacement.",
    10.5,
    gray,
)
fig.savefig(here / "route-197076.png")
