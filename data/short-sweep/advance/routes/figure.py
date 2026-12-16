"""Render the period chart from the published forward counts. Requires matplotlib."""

import csv
from pathlib import Path
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle

root = Path(__file__).resolve().parent
rows = {int(r["period"]): r for r in csv.DictReader((root / "data/counts.csv").open())}
ink, sub = "#14293D", "#40546A"
navy, blue, orange, pale = "#203B58", "#A8E0D6", "#FFAE63", "#EFF3F6"
plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 10, "text.color": ink})
fig = plt.figure(figsize=(13.5, 8.4), facecolor="white")
ax = fig.add_axes([0.085, 0.124, 0.892, 0.684])
ax.set(xlim=(-0.5, 14.5), ylim=(15.5, -0.5))
ax.set_axis_off()
for i, base in enumerate(range(128, 1088, 64)):
    ax.text(i, -0.99, str(base), ha="center", va="center", fontweight="bold", color=sub)
for j, r in enumerate(range(0, 64, 4)):
    accent = r in (20, 36)
    ax.text(
        -0.73,
        j,
        "+" + str(r),
        va="center",
        ha="right",
        color="#963B00" if accent else sub,
        fontweight="bold" if accent else "normal",
    )
    for i, base in enumerate(range(128, 1088, 64)):
        p = base + r
        d = rows[p]
        c = next(
            (
                col
                for k, col in [("base", navy), ("third", blue), ("joined", orange)]
                if int(d[k])
            ),
            pale,
        )
        ax.add_patch(
            Rectangle((i - 0.475, j - 0.451), 0.95, 0.902, color=c, linewidth=0)
        )
        if c != pale or p == 868:
            ax.text(
                i,
                j,
                str(p),
                ha="center",
                va="center",
                color="white" if c == navy else ink,
                fontweight="bold" if c == orange or p == 868 else "normal",
                fontsize=10.1,
            )
        if p == 868:
            ax.add_patch(
                Rectangle(
                    (i - 0.456, j - 0.425),
                    0.912,
                    0.85,
                    fill=False,
                    edgecolor=ink,
                    linewidth=1.3,
                    linestyle=(0, (2.6, 1.7)),
                )
            )
fig.text(
    0.038,
    0.942,
    "A return path fills the last two period classes",
    size=21,
    weight="bold",
)
fig.text(
    0.038,
    0.899,
    "Prepared starts with drift (−2, +2)     •     First 14 cyclic decisions   LLRLRRLLLRLLLL     •     Each period is the column plus the row",
    color=sub,
    size=11.4,
)
for x, c, label in [
    (0.039, navy, "Original nine-decision graph"),
    (0.283, blue, "Added by the 908 ending"),
    (0.504, orange, "Added by reconnecting the return"),
    (0.783, pale, "No path in these graphs"),
]:
    fig.add_artist(
        Rectangle(
            (x, 0.846),
            0.018,
            0.022,
            transform=fig.transFigure,
            facecolor=c,
            edgecolor="none",
        )
    )
    fig.text(x + 0.024, 0.857, label, size=10.6, va="center")
fig.text(0.039, 0.066, "868 is the last gap in this graph.", weight="bold", size=12)
fig.text(
    0.322,
    0.066,
    "Every multiple of four from 872 has a construction, including periods beyond the chart.",
    size=11.4,
)
fig.text(
    0.039,
    0.029,
    "A coloured cell records at least one least-period turn order. Other constructions and entry from a blank grid are separate questions.",
    size=10.6,
    color=sub,
)
fig.savefig(root / "periods.png", dpi=160)
