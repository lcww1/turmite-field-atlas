"""Optional figure from the coarsened unmodified boards and the edit lists."""

import numpy as np
import matplotlib as mpl

mpl.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.patheffects as fx
from matplotlib.colors import LinearSegmentedColormap
from matplotlib.patches import FancyArrowPatch
from compare import rows

ink = "#152f40"
grey = "#476071"
grid = "#d5e1e4"
face = "#f7faf9"
mpl.rcParams.update(
    {
        "font.family": "DejaVu Sans",
        "font.size": 10,
        "text.color": ink,
        "xtick.color": grey,
        "ytick.color": grey,
    }
)
fig = plt.figure(figsize=(11, 9.25), dpi=155, facecolor="white")


def title(x, y, t, size=10, color=ink, weight="regular", ha="left"):
    fig.text(x, y, t, fontsize=size, color=color, weight=weight, ha=ha, va="center")


title(0.056, 0.955, "How close was the ant to a permanent highway?", 20, weight="bold")
title(
    0.056,
    0.913,
    "Both ants followed parts of the same 252-turn cycle. Arrows project 600 periods from each failed read.",
    10.7,
    grey,
)
title(
    0.056,
    0.882,
    "Darker blocks contain more nonzero cells on the unedited grid. Each block covers 16 × 16 sites.",
    10.7,
    grey,
)

data = {r["number"]: r for r in rows("edits.csv")}
blocks = rows("context-blocks.csv.gz")
changes = rows("repairs.csv.gz")
palette = LinearSegmentedColormap.from_list("grid", [face, "#b9cfd3", "#52798a"])
for j, (n, accent, label) in enumerate(
    [("310716746", "#007467", "1 edit"), ("221959861", "#c44623", "12,537 edits")]
):
    z = data[n]
    left = 0.067 + 0.482 * j
    width = 0.395
    title(left, 0.826, "Rule " + n, 13.5, ink, "bold")
    title(left + width, 0.826, label, 15, accent, "bold", "right")
    title(
        left,
        0.795,
        f"{z['run']} matched turns   ·   {int(z['clock']):,} moves",
        10,
        grey,
    )
    image = np.zeros((320, 320), dtype=np.float32)
    for r in blocks:
        if r["number"] == n:
            image[160 + int(r["north"]) // 16, 160 + int(r["east"]) // 16] = (
                int(r["nonzero"]) / 256
            )
    ax = fig.add_axes([left, 0.301, width, width * 11 / 9.25])
    ax.imshow(
        image,
        origin="lower",
        extent=(-2560, 2560, -2560, 2560),
        interpolation="nearest",
        cmap=palette,
        vmin=0,
        vmax=1,
    )
    ax.set_xticks([-2000, 0, 2000])
    ax.set_yticks([-2000, 0, 2000])
    ax.tick_params(labelsize=9, length=0, pad=4)
    for a in ax.spines.values():
        a.set_edgecolor(grid)
    ax.axvline(0, color=ink, alpha=0.18, lw=0.75)
    ax.axhline(0, color=ink, alpha=0.18, lw=0.75)
    ax.plot(0, 0, "+", color=ink, markersize=7, mew=1.2)
    A = np.array([int(z["x"]), int(z["y"])])
    D = 600 * np.array([int(z["east"]), int(z["north"])])
    patch = FancyArrowPatch(
        A,
        A + D,
        color=accent,
        linewidth=2.4,
        arrowstyle="-|>",
        mutation_scale=15,
        shrinkA=0,
        shrinkB=0,
        zorder=6,
    )
    patch.set_path_effects([fx.Stroke(linewidth=4.6, foreground="white"), fx.Normal()])
    ax.add_patch(patch)
    ax.plot(*A, "o", ms=8, mfc=accent, mec="white", mew=1.7, zorder=7)
    ax.annotate(
        "failed read",
        xy=A,
        xytext=(-8, 14) if not j else (10, -8),
        textcoords="offset points",
        ha="right" if not j else "left",
        fontsize=9.6,
        weight="bold",
        color=ink,
        path_effects=[fx.withStroke(linewidth=3, foreground="white")],
    )
    ax.set_xlim(-2560, 2560)
    ax.set_ylim(-2560, 2560)
    title(left, 0.235, "Incompatible cells per 10 projected periods", 10.2, ink, "bold")
    values = [
        (int(r["first_wrong_without_this_change"]) - 1) // 2520
        for r in changes
        if r["number"] == n
    ]
    freq = np.bincount(values, minlength=60)
    assert len(freq) == 60 and sum(freq) == int(z["edits"])
    ax = fig.add_axes([left, 0.109, width, 0.105], facecolor=face)
    ax.bar(np.arange(60) * 10 + 5, freq, width=8.6, color=accent)
    ax.set_xlim(0, 600)
    ax.set_ylim(0, 260)
    ax.set_xticks((0, 100, 200, 300, 400, 500, 600))
    ax.set_yticks((0, 100, 200))
    ax.tick_params(labelsize=9, length=0, pad=4)
    for a in ax.spines.values():
        a.set_edgecolor(grid)
    ax.set_axisbelow(True)
    ax.yaxis.grid(color=grid, lw=0.65)
    if j == 0:
        ax.plot(5, 1, "o", ms=5, color=accent, clip_on=False)
        ax.annotate(
            "Only the current cell",
            xy=(5, 1),
            xytext=(71, 115),
            arrowprops=dict(arrowstyle="-", color=accent),
            fontsize=9.5,
            color=accent,
        )
title(
    0.056,
    0.048,
    "Map axes show east and north in lattice units. Bars count each incompatible cell at its first wrong turn.",
    9.7,
    grey,
)
title(
    0.056,
    0.023,
    "Minimum edits are for the specified pose and phase. A later return after a deviation remains possible.",
    9.7,
    grey,
)
fig.savefig("two-approaches.png", dpi=155)
