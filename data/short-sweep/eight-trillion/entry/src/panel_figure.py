"""Optional plot. Run from the evidence directory after src/score.py."""

from collections import Counter
from compare import rows
import matplotlib as mpl

mpl.use("Agg")
import matplotlib.pyplot as plt

out = rows("outcomes.csv")
n = Counter(q["outcome"] for q in out)
assert len(out) == 384 and n["resource"] == 0
ink = "#162f42"
grey = "#476072"
muted = "#7c98a8"
line = "#e3e9eb"
shade = "#f4f7f8"
colours = {"target": "#bf3d18", "drawing": "#6c4aa1", "other": "#89a9b6"}
mpl.rcParams.update({"font.family": "DejaVu Sans", "font.size": 10, "text.color": ink})
fig = plt.figure(figsize=(11.9, 10.6), dpi=145, facecolor="white")


def text(x, y, s, size=10, color=ink, bold=False, align="left"):
    fig.text(
        x,
        y,
        s,
        fontsize=size,
        color=color,
        weight="bold" if bold else "regular",
        va="center",
        ha=align,
    )


def point(x, y, marker, size, color, border="none"):
    fig.add_artist(
        plt.Line2D(
            [x],
            [y],
            transform=fig.transFigure,
            ls="none",
            marker=marker,
            ms=size,
            mfc=color,
            mec=border,
            mew=0.95,
        )
    )


text(0.043, 0.961, "Which of 384 rules found the 272-turn route?", 20, bold=True)
text(
    0.043,
    0.922,
    "Each row is one 32-letter parent. The eight columns append every possible three-letter suffix.",
    11,
    grey,
)
for x, key, label in [
    (0.051, "target", "Same order"),
    (0.278, "drawing", "Same drawing, other order"),
    (0.609, "other", "Other drawing"),
]:
    count = n["prior_" + key] + n["later_" + key]
    point(x, 0.876, "s", 11, colours[key])
    if key == "target":
        point(x, 0.876, "+", 6, "none", "white")
    text(x + 0.015, 0.876, f"{label}  ({count})", 10, ink, True)
point(0.825, 0.876, "o", 8, "white", muted)
text(0.84, 0.876, f"Finite  ({n['finite']})", 10, ink, True)
point(0.051, 0.839, "s", 10, ink)
text(0.066, 0.839, "By one billion moves", 10, grey)
point(0.278, 0.839, "o", 10, ink)
text(0.293, 0.839, "After one billion and by ten billion", 10, grey)
text(0.61, 0.839, "A hollow circle means no certified exit by ten billion.", 9.5, grey)
labels = ["LLL", "LLR", "LRL", "LRR", "RLL", "RLR", "RRL", "RRR"]
for side, origin in enumerate([0.044, 0.533]):
    left = origin + 0.064
    cell = 0.0465
    top = 0.751
    row = 0.0265
    text(origin + 0.02, 0.786, "Parent", 9.2, grey, True, "center")
    for j, label in enumerate(labels):
        text(left + (j + 0.5) * cell, 0.786, label, 9.5, grey, True, "center")
    for i in range(24):
        cy = top - i * row
        block = 1 + i + side * 24
        if i % 2 == 0:
            fig.add_artist(
                plt.Rectangle(
                    (origin - 0.004, cy - row / 2),
                    0.441,
                    row,
                    transform=fig.transFigure,
                    facecolor=shade,
                    edgecolor="none",
                    zorder=-2,
                )
            )
        text(origin + 0.02, cy, f"{block:02}", 10, grey, True, "center")
        for q in out:
            if int(q["parent"]) != block:
                continue
            j = labels.index(q["suffix"])
            cx = left + (j + 0.5) * cell
            status = q["outcome"]
            if status == "finite":
                point(cx, cy, "o", 6.8, "white", muted)
                continue
            age, what = status.split("_", 1)
            m = "s" if age == "prior" else "o"
            point(cx, cy, m, 12 if what == "target" else 10.5, colours[what])
            if what == "target":
                point(cx, cy, "+", 6, "none", "white")
text(0.043, 0.091, "When permanently translating paths begin", 11, ink, True)
text(
    0.043,
    0.061,
    f"By one billion     ·     {n['prior_target']} same order     ·     {n['prior_drawing']} same drawing in another order     ·     {n['prior_other']} other drawings",
    10,
    grey,
)
text(
    0.043,
    0.034,
    f"Later entries       ·     {n['later_target']} same order     ·     {n['later_drawing']} same drawing in another order     ·     {n['later_other']} other drawings",
    10,
    grey,
)
fig.savefig("panel-272.png")
