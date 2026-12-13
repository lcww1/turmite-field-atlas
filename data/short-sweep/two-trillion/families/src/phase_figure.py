"""Render the registered cyclic families, preserving their physical starting colours."""

from pathlib import Path
import csv, sys, io
from html import escape
from collections import Counter

root = Path(__file__).resolve().parent.parent


def load(name):
    with (root / name).open() as f:
        return list(csv.DictReader(f))


def emit(name, s):
    if "--check" in sys.argv:
        assert (root / name).read_text() == s
    else:
        (root / name).write_text(s)


panel = load("data/panel.csv")
c = {r["word"]: r for r in load("derived/classes.csv") if r["study"] == "panel"}
fams = load("derived/families.csv")
order = {q["family"]: i for i, q in enumerate(fams)}
out = []
cells = []
for f in fams:
    for q in sorted(
        (v for v in panel if v["family"] == f["family"]), key=lambda q: int(q["k"])
    ):
        w = q["word"]
        z = c[w]
        cells.append(
            dict(
                family=f["family"],
                background=q["k"],
                mirrored=q["mirrored"],
                word=w,
                reference=int(w == f["reference"]),
                status=z["status"],
                side_exponent=z["side_exponent"],
                period=z["period"],
                path=z["path"],
            )
        )
s = io.StringIO()
z = csv.DictWriter(s, fieldnames=cells[0].keys(), lineterminator="\n")
z.writeheader()
z.writerows(cells)
emit("derived/backgrounds.csv", s.getvalue())
counts = Counter(r["status"] for r in cells)
out.append(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1280 814" width="1280" height="814" role="img" aria-labelledby="title desc">'
)
out.append(
    '<title id="title">Twelve cyclic rules on all 138 starting backgrounds</title>'
)
out.append(
    '<desc id="desc">Columns give the starting colour and rows are cyclic families. Slow and growing use the maximum box side over the last decade. Highway cells give a period. Every value is available in backgrounds.csv.</desc>'
)
out.append(
    '<rect width="1280" height="814" fill="#fafaf6"/><g font-family="Arial,Helvetica,sans-serif" fill="#193645">'
)


def text(x, y, s, size=16, colour="#193645", weight=400, align="start", mono=False):
    font = ' font-family="Menlo,Consolas,monospace"' if mono else ""
    out.append(
        f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{weight}" text-anchor="{align}" fill="{colour}"{font}>{escape(str(s))}</text>'
    )


def rect(x, y, w, h, fill, stroke="none", sw=0):
    out.append(
        f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" rx="4"/>'
    )


text(36, 41, "Growth by background colour", 32, weight=700)
text(
    36,
    71,
    "138 blank starts grouped by cyclic rule  ·  Larger box side from 10 billion to 100 billion moves",
    18,
    "#45606b",
)
colours = dict(slow="#234868", growing="#006c5e", highway="#a64218")
for x, kind, name in [
    (37, "slow", "S   Slow"),
    (259, "growing", "G   Growing"),
    (506, "highway", "H   Highway"),
]:
    rect(x, 96, 20, 20, colours[kind])
    text(x + 31, 112, f"{name}  ({counts[kind]})", 17, weight=600)
rect(790, 96, 20, 20, "#234868")
rect(793, 99, 14, 14, "none", "white", 1.5)
text(822, 112, "Inset outline marks the reference start", 17)
text(36, 155, "Cyclic rule", 16, weight=600)
text(207, 155, "K", 16, weight=600, align="middle")
for k in range(12):
    text(270 + 85 * k, 155, k, 16, align="middle", weight=600)
for f in fams:
    row = order[f["family"]]
    y = 168 + row * 44 + int(row >= 6) * 16
    text(36, y + 25, f["family"], 17, weight=600, mono=True)
rect(36, 437, 1203, 1, "#bfcfca")
for q in cells:
    row = order[q["family"]]
    y = 168 + row * 44 + int(row >= 6) * 16
    k = int(q["background"])
    x = 230 + 85 * k
    kind = q["status"]
    if kind == "highway":
        label = "H " + q["period"]
    else:
        label = (
            ("S" if kind == "slow" else "G")
            + " "
            + format(float(q["side_exponent"]), ".2f")
        )
    out.append(
        "<g><title>"
        + q["word"]
        + " · "
        + kind
        + " · "
        + (q["period"] or q["side_exponent"])
        + "</title>"
    )
    rect(x, y, 80, 39, colours[kind])
    if q["reference"]:
        rect(x + 3, y + 3, 74, 33, "none", "white", 1.5)
    text(x + 40, y + 25, label, 15, "white", 600, "middle", True)
    out.append("</g>")
text(
    36,
    752,
    "K rotates the rule left by that many places. Complementing all turns restores L-first orientation when required.",
    16,
    "#425d69",
)
text(
    36,
    779,
    "S and G show log₁₀ of the side ratio. S is below 0.20. H gives the least repeating period in moves.",
    16,
    "#425d69",
)
out.append("</g></svg>\n")
emit("derived/backgrounds.svg", "".join(out))
