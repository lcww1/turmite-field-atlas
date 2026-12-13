"""Render the five selected streaks from the event tables."""

import csv

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle


def rows(name):
    with open("data/" + name + ".csv") as f:
        return list(csv.DictReader(f))


paper, ink, green, blue, grey, gold = (
    "#fbfaf5",
    "#142b32",
    "#0c6b5f",
    "#1862a0",
    "#d7ddd7",
    "#cf732b",
)
fig = plt.figure(figsize=(12, 5.6), facecolor=paper)
ax = fig.add_axes([0.19, 0.21, 0.75, 0.52], facecolor=paper)
cases = [r for r in rows("later") if r["inset"] != "4"]
cases.sort(
    key=lambda c: (
        -int(next(r["family_longest_streak"] for r in rows("rules") if r["atlas"] == c["atlas"]))
    )
)
fig.text(
    0.045, 0.90, "Five rules kept the same crossing pattern", size=23, weight="bold", color=ink
)
fig.text(
    0.046,
    0.82,
    "Each mark is one odd side. Coloured marks match the inset shown, the reads and both preparatory writes.",
    size=12,
    color=ink,
)
for j, c in enumerate(cases):
    w = c["atlas"]
    y = 4 - j
    d = int(c["inset"])
    ax.text(
        17.5,
        y + 0.14,
        c["tim"],
        ha="right",
        va="center",
        size=13,
        family="monospace",
        weight="bold",
        color=ink,
    )
    ax.text(17.5, y - 0.22, "d = " + str(d), ha="right", va="center", size=10, color=ink)
    last = int(c["side100"]) - 1
    hits = {int(r["side"]): r for r in rows("fields") if r["atlas"] == w and r["two_write"] == "1"}
    for s in range(21, last + 1, 2):
        if s not in hits:
            color = grey
        elif int(hits[s]["inset"]) != d:
            color = gold
        elif int(hits[s]["start"]) > 10**10:
            color = blue
        else:
            color = green
        ax.add_patch(Rectangle((s - 0.84, y - 0.255), 1.68, 0.51, facecolor=color))
    ax.text(
        last + 2.1,
        y,
        "+" + c["joint"],
        ha="left",
        va="center",
        fontsize=11,
        weight="bold",
        color=blue,
    )
ax.set_ylim(-0.5, 4.5)
ax.set_xlim(20, 155)
ax.set_xticks([21, 41, 61, 81, 101, 121, 141])
ax.tick_params(axis="x", color=grey, labelcolor=ink)
ax.set_yticks([])
for edge in ax.spines.values():
    edge.set_visible(False)
ax.spines["bottom"].set_visible(True)
ax.spines["bottom"].set_color(grey)
fig.text(0.046, 0.163, "Odd side at entry", color=ink, size=10)
for x, col, txt in [
    (0.047, green, "Through 10 billion moves"),
    (0.297, blue, "New matches to 100 billion"),
    (0.567, gold, "Different inset"),
    (0.757, grey, "Other crossing"),
]:
    fig.add_artist(Rectangle((x, 0.055), 0.016, 0.032, color=col, transform=fig.transFigure))
    fig.text(x + 0.023, 0.071, txt, va="center", size=11, color=ink)
plt.savefig("streaks.png", dpi=165)
