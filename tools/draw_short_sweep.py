"""Regenerate the Field Atlas short-sweep plates from the public extracts."""

from collections import defaultdict

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.lines import Line2D
from matplotlib.patches import Polygon, Rectangle
from matplotlib.ticker import NullLocator
from verify_short_sweep import DATA, analyse, measure, rows, statistics

DEST = DATA.parents[1] / "studies" / "short-sweep"
ink, leaf, muted, paper = "#142b32", "#006457", "#456165", "#fffef9"
mint, gold = "#aee7cf", "#ffa653"
col = {
    "compact": "#165dac",
    "highway": "#b34a0b",
    "square": "#007968",
    "confined": "#596576",
    "sprawl": "#643d79",
    "filler": "#8e293e",
}
marks = {"compact": "o", "highway": "o", "square": "s", "confined": "^", "sprawl": "D", "filler": "P"}
tracks, group, rules = analyse()
high = {q["rule"]: q for q in rows("highways")}
late = sorted((w for w in high if int(high[w]["path"]) > 10**9), key=lambda w: int(high[w]["path"]))
plt.rcParams.update(
    {
        "font.family": "DejaVu Sans",
        "text.color": ink,
        "axes.labelcolor": ink,
        "axes.spines.top": False,
        "axes.spines.right": False,
        "axes.edgecolor": "#b7c7c3",
        "axes.facecolor": paper,
        "xtick.color": muted,
        "ytick.color": muted,
        "axes.axisbelow": True,
        "axes.grid": True,
        "grid.color": "#dfe5e1",
        "grid.linewidth": 0.8,
        "font.size": 11,
        "axes.labelsize": 12,
        "axes.labelpad": 7,
        "figure.facecolor": paper,
        "legend.frameon": False,
    }
)


def heading(fig, n, title, sub):
    h = fig.get_figheight()
    fig.text(
        0.045,
        1 - 0.33 / h,
        "TURMITE FIELD ATLAS     /     SHORT RULES     +     " + n,
        family="monospace",
        fontsize=10,
        weight="bold",
        color=leaf,
    )
    fig.text(0.045, 1 - 0.81 / h, title, fontsize=24, family="serif")
    fig.text(0.045, 1 - 1.14 / h, sub, fontsize=12, color=muted)


def panel(ax, label):
    ax.set_title(label, loc="left", pad=12, fontsize=14, color=ink, weight="bold")


def save(fig, name):
    fig.savefig(DEST / (name + ".png"), dpi=180)
    plt.close(fig)


def highway_plate():
    paths = defaultdict(list)
    for q in rows("periods"):
        paths[q["rule"]].append([int(q[k]) for k in ("x", "y")])
    fig = plt.figure(figsize=(13, 7.4), facecolor=ink)
    fig.text(0.04, 0.92, "Seven late highways", fontsize=27, color=paper, family="serif")
    fig.text(
        0.961, 0.93, "BLANK START    /    NORTH UP", ha="right", family="monospace", color=mint, fontsize=11
    )
    fig.text(
        0.04,
        0.857,
        "Dots mark the first move counts from which the paths repeat. Each drawing follows eight periods.",
        color=paper,
        fontsize=13,
    )
    ax = fig.add_axes([0.06, 0.65, 0.88, 0.13], facecolor=ink)
    ax.set_xlim(0.9, 10.1)
    ax.set_ylim(0, 1)
    ax.grid(False)
    ax.axis("off")
    ax.hlines(0.4, 1, 10, color=mint, linewidth=1)
    for i in range(1, 11):
        ax.text(i, 0.18, str(i), color=mint, ha="center", va="top", fontsize=11)
        ax.vlines(i, 0.33, 0.47, color=mint, linewidth=1)
    ax.text(10, 0.95, "Billions of moves", ha="right", color=mint, fontsize=11)
    for i, w in enumerate(late):
        t = int(high[w]["path"]) / 1e9
        ax.scatter(t, 0.4, s=70, c=gold, zorder=3)
        ax.text(t, 0.74, str(i + 1), ha="center", va="center", weight="bold", color=gold, fontsize=12)
        left = 0.02 + i * 0.138
        path = fig.add_axes([left, 0.222, 0.129, 0.365], facecolor=ink)
        path.set_aspect("equal")
        path.axis("off")
        d = np.array([int(high[w][k]) for k in ("dx", "dy")])
        xy = np.array(paths[w])
        xy -= xy[0]
        for k in range(8):
            z = np.vstack([xy, d]) + k * d
            path.plot(*z.T, lw=1.25, color=paper if k == 0 else mint, solid_capstyle="round")
        path.plot(*(np.vstack([xy, d])).T, lw=1.25, color=paper)
        path.margins(0.09)
        middle = left + 0.0645
        fig.text(
            middle,
            0.178,
            f"{i + 1}  " + w,
            ha="center",
            color=gold,
            fontsize=12,
            family="monospace",
            weight="bold",
        )
        fig.text(middle, 0.126, "period " + high[w]["period"], ha="center", color=paper, fontsize=11)
    fig.text(
        0.5,
        0.043,
        "White starts the first full event cycle. Each path has its own scale. Repeated edges overlap.",
        ha="center",
        color=mint,
        fontsize=11,
    )
    save(fig, "seven-highways")


def phase_plate():
    fig, axes = plt.subplots(2, 2, figsize=(14, 11.3))
    fig.subplots_adjust(left=0.087, right=0.963, top=0.777, bottom=0.104, hspace=0.49, wspace=0.24)
    heading(
        fig,
        "01",
        "How much ground does each walk cover?",
        "The last available records span different clocks. Open orange circles locate the seven later highways in the first survey.",
    )
    keys = ["compact", "square", "confined", "sprawl", "filler", "highway"]
    handles = [
        Line2D(
            [],
            [],
            linestyle="",
            marker=marks[k],
            markerfacecolor="none" if k == "highway" else col[k],
            markeredgecolor=col[k],
            markeredgewidth=1.5,
            markersize=7,
            label=k.capitalize() if k != "highway" else "Before a late highway",
        )
        for k in keys
    ]
    fig.legend(
        handles=handles,
        ncol=6,
        loc="upper left",
        bbox_to_anchor=(0.038, 0.879),
        columnspacing=1.7,
        handletextpad=0.35,
    )
    base = {}
    for q in rows("records"):
        if q["source"] == "stage0" and q["rule"] in late:
            w = q["rule"]
            _, b, f, x = measure(q, tracks[w])
            base[w] = {
                "beta": b,
                "end_fill": f,
                "x": x,
                "eps4": float(q["eps4"]),
                "coast": int(q["outer"]) / (2 * np.pi * float(q["mean_radius"])),
            }
    for i, (ax, xd, yd, title, xlabel, ylabel) in enumerate(
        [
            (
                axes[0, 0],
                "beta",
                "end_fill",
                "A    Growth and fill",
                "Growth exponent β",
                "Fraction of box visited",
            ),
            (
                axes[0, 1],
                "beta",
                "x",
                "B    Growth and discovery rate",
                "Growth exponent β",
                "Rate exponent x",
            ),
            (
                axes[1, 0],
                "coast",
                "eps4",
                "C    Frontier shape",
                "Coastline ratio",
                "Fourfold amplitude ε₄",
            ),
        ]
    ):
        panel(ax, title)
        ax.set_xlabel(xlabel)
        ax.set_ylabel(ylabel)
        for w, v in rules.items():
            if not v[xd] or not v[yd]:
                continue
            k = v["display"]
            ax.scatter(
                v[xd],
                float(v[yd]),
                color=col[k],
                marker=marks[k],
                s=45,
                edgecolor=paper,
                linewidth=0.7,
                alpha=0.85,
                zorder=3,
            )
        ax.scatter(
            [q[xd] for q in base.values()],
            [q[yd] for q in base.values()],
            s=72,
            facecolors="none",
            edgecolors=col["highway"],
            linewidth=1.5,
            zorder=4,
        )
        if i < 2:
            ax.axvline(2 / 3, color=muted, lw=1.15, ls="--")
            ax.set_xlim(-0.06, 3.05)
            ax.set_xticks(np.arange(0, 3.01, 0.5))
        if i == 0:
            ax.set_ylim(0.24, 1.07)
            ax.annotate(
                "LRLRRR",
                (rules["LRLRRR"]["beta"], rules["LRLRRR"]["end_fill"]),
                xytext=(10, 8),
                textcoords="offset points",
                color=col["sprawl"],
            )
            ax.annotate(
                "LLRLRRR",
                (rules["LLRLRRR"]["beta"], rules["LLRLRRR"]["end_fill"]),
                xytext=(-8, -20),
                ha="right",
                textcoords="offset points",
                color=leaf,
            )
            ax.text(0.26, 0.29, "β = ⅔", color=muted, fontsize=11)
        elif i == 1:
            ax.set_ylim(-2.05, 2.38)
            ax.axhline(-1, color=muted, ls=":", lw=1)
            ax.text(2.96, -0.88, "x = −1", ha="right", color=muted)
            ax.annotate(
                "LRRRRLLR",
                (rules["LRRRRLLR"]["beta"], rules["LRRRRLLR"]["x"]),
                xytext=(10, 6),
                textcoords="offset points",
                color=col["filler"],
            )
        else:
            ax.set_yscale("log")
            ax.annotate(
                "LRRLRLLL",
                (rules["LRRLRLLL"]["coast"], float(rules["LRRLRLLL"]["eps4"])),
                xytext=(-10, 10),
                ha="right",
                textcoords="offset points",
                color=col["sprawl"],
            )
    ax = axes[1, 1]
    panel(ax, "D    Excess above ⅔ in 95 compact words")
    b = statistics(tracks, group, rules) - 2 / 3
    avg = b.mean(axis=1)
    err = b.std(axis=1, ddof=1) / np.sqrt(b.shape[1])
    ax.errorbar(range(4), avg, yerr=err, marker="o", lw=2, ms=7, color=col["compact"], capsize=5)
    ax.axhline(0, lw=1, color=muted)
    ax.set_xlim(-0.4, 3.4)
    ax.set_xticks(range(4), ["10⁷–10⁸", "10⁸–10⁹", "10⁹–10¹⁰", "10¹⁰–10¹¹"])
    ax.set_ylim(-0.001, 0.017)
    ax.set_yticks([0, 0.004, 0.008, 0.012, 0.016])
    ax.set_xlabel("Fitted interval in moves")
    ax.set_ylabel("Mean β − ⅔")
    for i, v in enumerate(avg):
        ax.text(i, v + err[i] + 0.00075, f"+{v:.4f}", ha="center", color=col["compact"], weight="bold")
    fig.text(
        0.045,
        0.031,
        "A–C show 190, 137 and 188 measured pairs, plus the seven earlier positions. D shows one standard error across words.",
        color=muted,
    )
    save(fig, "phase-1e11")


def rate(ts, counts):
    times = np.array(ts, dtype=float)
    return np.sqrt(times[:-1] * times[1:]), np.diff(counts) / np.diff(times)


def series(w, limit=10**11):
    a = tracks[w]
    t = [k for k in a if k <= limit]
    return rate(t, [a[k][0] for k in t])


def novelty_plate():
    fig = plt.figure(figsize=(14, 11.3))
    heading(
        fig,
        "02",
        "When the pace of discovery changes",
        "One discovery means the ant entered a cell for the first time. Each rate is plotted at the geometric midpoint of its interval.",
    )
    grid = fig.add_gridspec(
        2,
        2,
        height_ratios=[1.14, 1],
        left=0.092,
        right=0.958,
        top=0.82,
        bottom=0.106,
        hspace=0.53,
        wspace=0.29,
    )
    ax = fig.add_subplot(grid[0, :])
    panel(ax, "A    How quickly each group finds new ground")
    ax.set(
        xscale="log",
        yscale="log",
        xlim=(8e2, 1.2e11),
        ylim=(1e-10, 1.3),
        ylabel="New cells per move",
        xlabel="Moves since blank start",
    )
    groups = [
        ("highway", [w for w, v in rules.items() if v["baseline"] == "highway"], 10**7, "Earlier highways"),
        (
            "sprawl",
            [
                w
                for w, v in rules.items()
                if v["baseline"] == "sprawl" or (v["baseline"] == "square" and v["moves"] == 10**9)
            ],
            10**9,
            "Early squares and sprawl",
        ),
        *[
            (k, [w for w in group if group[w] == rules[w]["final"] == k], 10**11, k.capitalize())
            for k in ("square", "compact", "confined")
        ],
    ]
    for k, words, end, name in groups:
        t, _y = series(words[0], end)
        samples = []
        for w in words:
            u, v = series(w, end)
            assert np.array_equal(t, u)
            samples.append(v)
        lo, mid, hi = np.percentile(samples, [25, 50, 75], axis=0)
        use = lo > 0
        ax.fill_between(t, lo, hi, where=use, alpha=0.12, lw=0, color=col[k])
        ax.plot(t, np.where(mid > 0, mid, np.nan), lw=2.25, color=col[k], label=f"{name} ({len(words)})")
    ax.axvline(1e9, color=muted, lw=1, ls="--")
    ax.text(8.2e8, 0.008, "First budget", ha="right", color=muted)
    ax.legend(loc="lower left", ncol=2, fontsize=10.5)
    ax.set_yticks(10.0 ** np.arange(-10, 1, 2))
    ax = fig.add_subplot(grid[1, 0])
    panel(ax, "B    Eleven changes since a billion moves")
    ax.set(
        xscale="log",
        yscale="log",
        xlim=(3e8, 1.3e11),
        ylim=(2.7e-4, 1.2),
        ylabel="New cells per move",
        xlabel="Moves since blank start",
    )
    for w in late:
        t, n = series(w, int(high[w]["path"]))
        ax.plot(t, n, lw=1.25, color=col["highway"], alpha=0.74)
        ax.scatter(t[-1], n[-1], s=25, fc=col["highway"], ec=paper, lw=0.6, zorder=5)
    for w, c, ls in [
        ("LRRRRLLR", col["filler"], "-"),
        ("LRLRRR", leaf, "-"),
        ("LRRLLLLR", col["sprawl"], "-"),
        ("LRRLRLLL", col["sprawl"], "--"),
    ]:
        t, n = series(w)
        ax.plot(t, n, color=c, lw=1.9, ls=ls)
        ax.scatter(t[-1], n[-1], s=31, fc=c, ec=paper, lw=0.7, zorder=4)
    ax.text(2.3e10, 0.5, "LRRRRLLR", va="center", color=col["filler"], fontsize=10)
    ax.text(2.3e10, 0.25, "LRLRRR", va="center", color=leaf, fontsize=10)
    ax.text(4.1e8, 0.0075, "Seven before\na highway", color=col["highway"], fontsize=10.5)
    ax.text(1.65e10, 0.0021, "Two sprawl labels", color=col["sprawl"], fontsize=10.5)
    ax = fig.add_subplot(grid[1, 1])
    panel(ax, "C    Four compact walks beyond the survey")
    ax.set(
        xscale="log",
        yscale="log",
        xlim=(9.5e10, 1.06e13),
        ylim=(6e-5, 9.5e-4),
        xlabel="Moves since blank start",
        ylabel="New cells per move",
    )
    for w, c in [("LRL", col["compact"]), ("LRR", leaf), ("LRLL", col["sprawl"]), ("LRRR", col["highway"])]:
        v = [(int(q["moves"]), int(q["visited"])) for q in rows("long-hunts") if q["rule"] == w]
        t, n = rate(*zip(*v))
        assert min(n) > 0
        ax.plot(t, n, c=c, label=w, lw=1.65, marker=".", ms=4)
    ax.set_yticks([1e-4, 2e-4, 4e-4, 8e-4], ["0.0001", "0.0002", "0.0004", "0.0008"])
    ax.yaxis.set_minor_locator(NullLocator())
    ax.legend(ncol=2, loc="upper right", columnspacing=1, handlelength=1.6, fontsize=10)
    fig.text(
        0.045,
        0.032,
        "A shows medians and the middle half where positive. B stops orange traces before path onset. C uses separate frontier scans.",
        color=muted,
    )
    save(fig, "novelty-1e11")


def orbit_plate():
    fig = plt.figure(figsize=(14, 21.8))
    heading(
        fig,
        "03",
        "One turn cycle, several starting colours",
        "Each row is a cyclic rule. A column starts it on colour K. A raised m marks reflection. Empty slots add no distinct word.",
    )
    code = {"compact": "C", "square": "S", "sprawl": "P", "filler": "F", "confined": "Q", "highway": "H"}
    for i, k in enumerate(("compact", "square", "confined", "highway", "sprawl", "filler")):
        x = 0.045 + i * 0.154
        fig.text(x, 0.929, code[k] + "   " + k.capitalize(), fontsize=12, weight="bold", color=col[k])
    fig.text(
        0.045,
        0.908,
        "Each cell gives the word and its class with β or highway period p. Shorter growth records show the clock or a cell limit (cap).",
        color=muted,
        fontsize=12,
    )
    fig.text(
        0.045,
        0.892,
        "A corner triangle shows the previous class for all eleven net changes. The outlined cell briefly met the square test at 10 billion.",
        color=muted,
        fontsize=12,
    )
    ax = fig.add_axes([0.038, 0.038, 0.924, 0.845])
    ax.set(xlim=(-1.2, 8.02), ylim=(38, -0.85))
    ax.axis("off")
    reps = sorted({v["orbit"] for v in rules.values()}, key=lambda r: (len(r), r))
    for k in range(8):
        ax.text(
            k + 0.5, -0.38, f"K = {k}", fontsize=12, weight="bold", ha="center", va="center", color=leaf
        )
    ax.text(-0.11, -0.38, "Cycle", ha="right", va="center", weight="bold", fontsize=12)
    for j, rep in enumerate(reps):
        ax.text(
            -0.11, j + 0.5, rep, ha="right", va="center", family="monospace", fontsize=12, weight="bold"
        )
        for k in range(len(rep)):
            ax.add_patch(Rectangle((k + 0.012, j + 0.03), 0.976, 0.94, color="#eef1ed", lw=0))
    positions = set()
    for w, v in rules.items():
        j, k = reps.index(v["orbit"]), v["K"]
        assert (j, k) not in positions
        positions.add((j, k))
        c = v["display"]
        ax.add_patch(Rectangle((k + 0.012, j + 0.03), 0.976, 0.94, color=col[c], lw=0))
        if v["baseline"] != c:
            ax.add_patch(
                Polygon(
                    [(k + 0.02, j + 0.05), (k + 0.18, j + 0.05), (k + 0.02, j + 0.42)],
                    fc=col[v["baseline"]],
                    ec=paper,
                    lw=1.1,
                )
            )
        if w == "LLLRRRRR":
            ax.add_patch(Rectangle((k + 0.032, j + 0.08), 0.936, 0.84, ec="#ffdd7d", fc="none", lw=1.8))
        ax.text(
            k + 0.5,
            j + 0.35,
            w + ("ᵐ" if v["mirrored"] else ""),
            family="monospace",
            weight="bold",
            fontsize=10.7,
            ha="center",
            va="center",
            color="white",
        )
        val = "p " + high[w]["period"] if c == "highway" else "cycle" if w == "L" else f"{v['beta']:.2f}"
        stop = (
            "cap"
            if v["stop"] == "large"
            else {10**9: "1B", 10**10: "10B", 93415538688: "93B", 10**6: "1M"}.get(v["moves"], "")
        )
        ax.text(
            k + 0.5,
            j + 0.71,
            (code[c] + "  " + val + "  " + stop).strip(),
            ha="center",
            va="center",
            color="white",
            fontsize=9.5,
        )
    fig.text(
        0.045,
        0.017,
        "M = million moves, B = billion moves. Unmarked growth fits end at 100B. Cap fits end at the last scheduled sample, 17.78B.",
        color=muted,
    )
    save(fig, "orbits-1e11")


if __name__ == "__main__":
    highway_plate()
    phase_plate()
    novelty_plate()
    orbit_plate()
