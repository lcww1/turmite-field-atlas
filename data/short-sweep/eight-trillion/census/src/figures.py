"""Deterministic SVGs from the census and archived arrivals."""

import sys
from collections import Counter
from html import escape
from crossing import DERIVED, ROOT, FIT, read

ink = "#193645"
muted = "#47636c"
paper = "#fafaf6"
teal = "#006c5e"
rust = "#a64218"
navy = "#234868"
line = "#b4c7c7"
palette = {"slow": navy, "growing": teal, "highway": rust}
W = 1320


class Figure:
    def __init__(self, title, desc, H):
        self.svg = [
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" role="img" aria-labelledby="title desc">',
            '<title id="title">'
            + escape(title)
            + '</title><desc id="desc">'
            + escape(desc)
            + "</desc>",
            f'<rect width="{W}" height="{H}" fill="{paper}"/><g font-family="Arial,Helvetica,sans-serif">',
        ]
        self.text(36, 47, title, 32, ink, 700)

    def text(self, x, y, t, size=16, col=ink, bold=400, pos="start", mono=False):
        font = ' font-family="Menlo,Consolas,monospace"' if mono else ""
        self.svg.append(
            f'<text x="{x}" y="{y}" text-anchor="{pos}" font-size="{size}" font-weight="{bold}" fill="{col}"{font}>{escape(str(t))}</text>'
        )

    def rect(self, x, y, w, h, fill, r=0):
        self.svg.append(
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{fill}" rx="{r}"/>'
        )

    def tooltip(self, v):
        self.svg.append("<g><title>" + escape(v) + "</title>")

    def close(self):
        self.svg.append("</g>")

    def save(self, path):
        s = "\n".join(self.svg + ["</g></svg>", ""])
        if "--check" in sys.argv:
            assert path.read_text() == s, path
        else:
            path.write_text(s)


def phases():
    roster = read(DERIVED / "census.csv")
    families = read(DERIVED / "census-families.csv")
    a = Figure(
        "Two minority turns, 115 starting colours",
        "Ten cyclic families at lengths eleven and twelve, in order of the shorter gap between right turns. Each column selects the initial background. Every value is in census.csv.",
        742,
    )
    a.text(
        36,
        79,
        "Each row shows one cyclic rule. K rotates it left by that many places, selecting the starting colour.",
        19,
        muted,
    )
    counts = Counter(q["label"] for q in roster)
    for x, kind, label in [
        (36, "slow", "S   Slow"),
        (270, "growing", "G   Growing"),
        (536, "highway", "H   Highway"),
    ]:
        a.rect(x, 103, 20, 20, palette[kind], 3)
        a.text(x + 30, 119, label + "  (" + str(counts[kind]) + ")", 17, ink, 600)
    a.svg.append(f'<path fill="{ink}" d="M814 103 h18 v18 Z"/>')
    a.text(844, 119, "Beyond the earlier 32,768-square board", 17, ink, 600)
    for x, z in [(36, "Cyclic rule"), (171, "Gap"), (220, "Sample")]:
        a.text(x, 162, z, 16, ink, 600)
    x0 = 302
    for k in range(12):
        a.text(x0 + 82 * k + 39, 162, f"K {k}", 16, ink, 600, "middle")
    for i, f in enumerate(families):
        y = 177 + 44 * i + int(i >= 5) * 18
        a.text(36, y + 25, f["family"], 17, ink, 600, "start", True)
        a.text(186, y + 25, f["gap"], 17, ink, 600, "middle")
        a.text(220, y + 25, f["source"], 16, muted)
        cells = [q for q in roster if q["family"] == f["family"]]
        assert len(cells) == len(f["family"])
        for q in cells:
            k = int(q["K"])
            x = x0 + 82 * k
            kind = q["label"]
            lab = (
                ("H " + q["measured_period"])
                if kind == "highway"
                else (kind[0].upper() + " " + "%.2f" % float(q["slope"]))
            )
            a.tooltip(
                q["rule"]
                + " · "
                + kind
                + " · "
                + (q["measured_period"] or q["slope"])
                + " · "
                + q["source"]
            )
            a.rect(x, y, 78, 39, palette[kind], 4)
            if q["beyond_32768"] == "1":
                a.svg.append(f'<path fill="white" d="M{x + 62} {y + 3} h13 v13 Z"/>')
            a.text(x + 39, y + 25, lab, 15, "#ffffff", 600, "middle", True)
            a.close()
    a.rect(36, 403, 1248, 1, line)
    a.text(
        36,
        668,
        "Gap is the shortest cyclic distance between the R turns. Adjacent R turns have gap 1. H gives the period in moves.",
        16,
        muted,
    )
    a.text(
        36,
        696,
        "S and G give log₁₀ of the ratio of the longer visited side at 100 billion and 10 billion moves. S is below 0.20.",
        16,
        muted,
    )
    a.text(
        36,
        723,
        "The earlier sample supplied four rows. All six remaining rows were measured here. The repeated 12-letter rule at gap 6 is omitted.",
        16,
        muted,
    )
    a.save(DERIVED / "phase-map.svg")


def sequence():
    cohorts = [
        ("Primary panel", DERIVED),
        ("Separate replication", ROOT / "replication"),
    ]
    row_count = sum(
        len([q for q in read(p / "rules.csv") if q.get("control", "0") == "0"])
        for _, p in cohorts
    )
    a = Figure(
        "Do two-write crossings persist?",
        "First arrivals for odd sides from 21 upwards. One mark per arrival, in side order. The primary study and independent extension appear separately. Forecast scores exclude open crossings and missing predictions.",
        318 + row_count * 29,
    )
    a.text(
        36,
        79,
        "Each strip begins at the first eligible odd arrival in its interval. Marks follow side order, with a wider scale on the right.",
        18,
        muted,
    )
    for x, col, lab in [
        (36, teal, "Early match or later hit"),
        (311, "#5d53b5", "Later match at new d"),
        (570, "#c5d0d6", "Other crossing"),
        (772, rust, "Open crossing"),
    ]:
        a.rect(x, 102, 19, 19, col, 3)
        a.text(x + 30, 118, lab, 17, ink, 600)
    a.text(1002, 118, "–   No forecast or no score", 17, ink, 600)
    data = []
    for title, p in cohorts:
        rules = [q for q in read(p / "rules.csv") if q.get("control", "0") == "0"]
        early = read(p / "early-crossings.csv")
        late = [q for q in read(p / "crossings.csv") if int(q["start"]) > FIT]
        data.append((title, rules, early, late))
    maxearly = max(
        sum(q["rule"] == z["rule"] for q in early)
        for _, rules, early, _ in data
        for z in rules
    )
    maxlate = max(
        sum(q["rule"] == z["rule"] for q in late)
        for _, rules, _, late in data
        for z in rules
    )
    starts = [245, 756]
    widths = [420, 303]
    spacing = [min(13, widths[0] / maxearly), min(16, widths[1] / maxlate)]
    y = 151
    for title, rules, early, late in data:
        a.rect(34, y - 8, 1251, 1, line)
        a.text(36, y + 19, title, 18, ink, 700)
        a.text(245, y + 19, "Through 10 billion", 17, ink, 600)
        a.text(703, y + 19, "Inset", 16, ink, 600, "middle")
        a.text(756, y + 19, "From 10 to 100 billion", 17, ink, 600)
        a.text(1123, y + 19, "Hits / tests", 16, ink, 600, "middle")
        a.text(1241, y + 19, "Longest", 16, ink, 600, "middle")
        y += 34
        for r in rules:
            w = r["rule"]
            a.text(36, y + 16, w, 17, ink, 500, "start", True)
            for k, collection in enumerate((early, late)):
                seq = [q for q in collection if q["rule"] == w]
                step = spacing[k]
                a.rect(starts[k], y + 9, widths[k], 1, "#e1e7e6")
                for i, q in enumerate(seq):
                    col = (
                        rust
                        if not q["gap"]
                        else teal
                        if q["joint"] == "1"
                        else "#c5d0d6"
                    )
                    if k and q["joint"] == "1" and q["inset"] != r["inset"]:
                        col = "#5d53b5"
                    a.tooltip(
                        w
                        + " · side "
                        + q["side"]
                        + " · "
                        + ("open at cut" if not q["gap"] else q["gap"] + " moves")
                        + (" · d = " + q["inset"] if q["joint"] == "1" else "")
                    )
                    a.rect(
                        round(starts[k] + i * step, 2),
                        y,
                        round(step - min(1.5, 0.17 * step), 2),
                        19,
                        col,
                    )
                    a.close()
            score = (r["hits"] + " / " + r["eligible"]) if int(r["eligible"]) else "–"
            a.text(703, y + 16, r["inset"] or "–", 16, ink, 600, "middle")
            a.text(
                1123,
                y + 16,
                score,
                16,
                teal if int(r["hits"]) else muted,
                600,
                "middle",
            )
            a.text(1241, y + 16, r["overall_streak"], 16, ink, 600, "middle")
            y += 29
        y += 11
    a.text(
        36,
        y + 13,
        "The inset d comes from the final complete match by 10 billion. Each later hit must use exactly that d.",
        16,
        muted,
    )
    a.text(
        36,
        y + 41,
        "Longest counts matches in a streak, including singletons. Open waits have no odd arrival and are listed separately.",
        16,
        muted,
    )
    a.save(DERIVED / "persistence.svg")


if __name__ == "__main__":
    phases()
    sequence()
