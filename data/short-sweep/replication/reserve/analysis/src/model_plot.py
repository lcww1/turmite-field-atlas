"""Visual comparison of the two fixed horizon forecasts. Units are percentage points."""

import sys, csv
from pathlib import Path
from statistics import mean
import numpy as np
import matplotlib as mpl

mpl.use("Agg")
from matplotlib import pyplot as plt

teal = "#00776a"
ink = "#143D3A"
orange = "#b34b23"
muted = "#48625f"
paper = "#f9faf6"
grey = "#c9d7d2"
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
root = Path("analysis/tables")


def read(n):
    return list(csv.DictReader(open(root / (n + ".csv"))))


dec = {int(r["horizon"]): r for r in read("decision")}
by = {(v["cycle"], int(v["horizon"])): v for v in read("cycle_scores")}
cs = sorted((c for c, t in by if t == 8), key=lambda c: (len(c), c))
fig = plt.figure(figsize=(13.3, 7.9))


def tx(x, y, t, size=10, **k):
    fig.text(x, y, t, fontsize=size, **k)


tx(
    0.045,
    0.951,
    "AREA FORECASTS    /    69 RESERVED PHASES",
    10,
    color=teal,
    weight="bold",
)
tx(
    0.045,
    0.893,
    "Does fixing the exponent at ⅔ improve the forecast?",
    22,
    fontfamily="DejaVu Serif",
)
tx(
    0.045,
    0.849,
    "Each dot is the mean difference in absolute percentage error within one cycle. The large diamond gives each cycle equal weight.",
    10.7,
    color=muted,
)
tx(0.045, 0.775, "Cycle", 11, weight="bold")
for n, h in enumerate((4, 8)):
    x = 0.158 + n * 0.425
    info = dec[h]
    tx(
        x,
        0.775,
        f"{h} trillion moves   ·   {info['matched']} compact walks",
        12,
        weight="bold",
    )
    ax = fig.add_axes([x, 0.205, 0.363, 0.536])
    lim = max(
        0.5,
        np.ceil(
            10
            * max(
                abs(float(z["pooled_minus_fixed"]))
                for z in by.values()
                if z["pooled_minus_fixed"]
            )
        )
        / 10,
    )
    ax.set_xlim(-lim, lim)
    ax.set_ylim(-1.1, len(cs) + 2)
    ax.invert_yaxis()
    ax.axvline(0, color=muted, lw=1)
    ax.grid(axis="x", lw=0.7, color="#d9e2df")
    ax.spines["left"].set_visible(False)
    ax.tick_params(axis="y", length=0, pad=22)
    ax.set_xticks([-0.4, -0.2, 0, 0.2, 0.4])
    ax.set_xticklabels(["−0.4", "−0.2", "0", "+0.2", "+0.4"])
    ticks = list(range(len(cs))) + [len(cs) + 0.85]
    names = cs + ["Mean"]
    ax.set_yticks(ticks)
    ax.set_yticklabels(
        names if n == 0 else [""] * len(ticks),
        fontfamily="DejaVu Sans Mono",
        fontsize=8.7,
    )
    ax.axhline(len(cs) - 0.1, color=grey)
    for j, c in enumerate(cs):
        row = by[c, h]
        ax.text(
            -lim * 1.07,
            j,
            row["n"],
            ha="center",
            va="center",
            color=muted,
            fontsize=8,
            clip_on=False,
        )
        if not row["pooled_minus_fixed"]:
            continue
        z = float(row["pooled_minus_fixed"])
        colour = teal if z < 0 else orange
        ax.plot([-lim, lim], [j, j], color="#e5ebe8", lw=0.6, zorder=0)
        ax.plot([0, z], [j, j], color=colour, lw=1.7)
        ax.scatter(z, j, color=colour, s=26, zorder=4)
    v = float(info["gap"])
    ax.scatter(v, ticks[-1], marker="D", s=57, color=ink, zorder=5)
    ax.text(
        0.175 if abs(v) < 0.13 else -0.29,
        ticks[-1],
        f"{v:+.4f}",
        va="center",
        fontweight="bold",
    )
    ax.set_xlabel("Pooled error − fixed error (percentage points)", labelpad=5)
    tx(x, 0.101, "←  Pooling wins", 10, color=teal, weight="bold")
    tx(x + 0.355, 0.101, "⅔ wins  →", 10, color=orange, ha="right", weight="bold")
tx(
    0.046,
    0.04,
    "Small numbers give the count of phases. Forecasts use only the original two-trillion areas and estimates. The primary comparison is at eight trillion.",
    9.5,
    color=muted,
)
fig.savefig("analysis/models.png", dpi=174)
