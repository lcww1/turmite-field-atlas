"""Optional geometrical comparison of two similar but distinct diagonal strips."""

from pathlib import Path

import matplotlib as mpl

mpl.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
from matplotlib.patches import Rectangle

from compare import rows

data = Path("examples")
edges = rows(data / "edge-classes.csv")
period = rows(data / "turns.csv")
colors = {"target": "#c04415", "rival": "#6744a1", "common": "#819ba9"}
ink = "#173447"
grey = "#455e6a"
mpl.rcParams.update({"font.family": "DejaVu Sans", "font.size": 10, "text.color": ink})
fig = plt.figure(figsize=(11, 7.65), dpi=155)


def label(x, y, s, size=10, color=ink, bold=False):
    fig.text(
        x,
        y,
        s,
        color=color,
        fontsize=size,
        weight="bold" if bold else "regular",
        va="center",
    )


label(0.045, 0.946, "Two highways with the same period", 19, bold=True)
label(
    0.045,
    0.895,
    "The 39 highways with period 272 follow 15 turn cycles on just two undirected drawings.",
    11,
    grey,
)
for x, k, s in (
    (0.048, "common", "78 shared edges"),
    (0.355, "target", "3 only on the target"),
    (0.675, "rival", "3 only on the rival"),
):
    fig.add_artist(
        Line2D(
            [x, x + 0.036],
            [0.838, 0.838],
            lw=3.2,
            transform=fig.transFigure,
            color=colors[k],
        )
    )
    label(x + 0.048, 0.838, s, 10, colors[k] if k != "common" else ink, True)
ax = fig.add_axes([0.045, 0.457, 0.91, 0.338])
ax.set_aspect("equal", adjustable="box")
ax.set_xlim(-6, 18)
ax.set_ylim(-4, 4)
ax.axis("off")
ax.add_patch(Rectangle((-6, -2), 24, 4, color="#eff4f6"))
ax.add_patch(Rectangle((13.5, -2), 4.5, 4, color="#f6edef"))
for y in (-2, 2):
    ax.axhline(y, color="#b8c8cf", lw=0.85, ls=(0, (3, 4)))
for q in edges:
    v, u = int(q["y_minus_x"]), int(q["x_mod_2"])
    k = q["membership"]
    dx = 1 if q["axis"] == "H" else -1
    for s in range(-4, 4):
        if (s - v - 2 * u) % 4:
            continue
        alpha = 1 if -2 <= s < 2 else 0.22
        ax.plot(
            [-v, -v + dx],
            [s, s + 1],
            c=colors[k],
            lw=1.5 if k == "common" else 3.1,
            alpha=alpha,
            zorder=3 if k != "common" else 2,
            solid_capstyle="round",
        )
label(
    0.045,
    0.430,
    "One diagonal repeat lies between the dashed lines. Pale copies show how each edge continues.",
    10,
    grey,
)
label(0.045, 0.367, "Where trial 10-3 departs from the target order", 13, bold=True)
label(
    0.045,
    0.318,
    "The two cycles agree for 250 consecutive turns. All 14 differences lie in this 22-turn segment.",
    10.5,
    grey,
)
left = 0.185
size = 0.0350
for j, q in enumerate(period[-2:] + period[:20]):
    x = left + j * size
    if q["mismatch"] == "1":
        fig.add_artist(
            Rectangle(
                (x - 0.001, 0.131),
                size - 0.002,
                0.102,
                transform=fig.transFigure,
                facecolor="#f9e9dc",
                edgecolor="none",
                zorder=-2,
            )
        )
    for key, y, color in [
        ("full_phase", 0.254, grey),
        ("target", 0.204, colors["target"]),
        ("trial_10_3", 0.157, colors["rival"]),
    ]:
        char = q[key]
        fig.text(
            x + size / 2,
            y,
            char,
            ha="center",
            va="center",
            color=color if key == "full_phase" or q["mismatch"] == "1" else grey,
            fontsize=8.5 if key == "full_phase" else 11.5,
            fontfamily="DejaVu Sans Mono",
            weight="normal" if key == "full_phase" else "bold",
        )
label(0.045, 0.254, "Trial phase", 9, grey)
label(0.045, 0.204, "Target", 10, colors["target"], True)
label(0.045, 0.157, "Trial 10-3", 10, colors["rival"], True)
label(
    0.045,
    0.074,
    "Shading marks differences at the closest cyclic alignment. Trial 15-3 follows the same rival order, 18 phases later.",
    9.5,
    grey,
)
fig.savefig(data / "two-drawings.png")
