"""Display denominators and unavailable starts alongside the retrospective split."""

from crossing import ROOT, read
from figures import Figure, ink, muted, navy, teal, rust, paper, line
from collections import Counter

folder = ROOT / "comparison"
rows = read(folder / "by-cycle.csv")
a = Figure(
    "Where does slow growth appear among two-turn families?",
    "Each cell reports slow walks divided by measured walks with finite status in the ledger. The outline shows a retrospective threshold, tested on the same observations that suggested it.",
    623,
)
a.text(
    36,
    79,
    "Slow starts / direct finishers with finite evidence in the ledger. The counts use the decade from 10 to 100 billion.",
    18,
    muted,
)
for x, col, label in [
    (37, navy, "All slow"),
    (224, teal, "All growing"),
    (450, rust, "Both"),
    (639, "#dfe9e9", "No finite pair"),
    (920, "#fbfbfb", ""),
]:
    if label:
        a.rect(x, 107, 23, 22, col, 3)
        a.text(x + 34, 124, label, 17, ink, 600)
a.svg.append(
    f'<rect x="915" y="107" width="27" height="22" rx="4" fill="none" stroke="{ink}" stroke-width="2.5"/>'
)
a.text(954, 124, "Fitted region   n ≥ 4g − 1", 17, ink, 600)
x0, y0 = 148, 186
sx, sy = 143, 61
a.text(36, 170, "Gap g", 17, ink, 600)
for n in range(5, 13):
    a.text(x0 + sx * (n - 5) + 66, 170, f"n = {n}", 17, ink, 600, "middle")
for g in range(1, 6):
    y = y0 + sy * (g - 1)
    a.text(62, y + 32, g, 20, ink, 600, "middle")
    j = max(5, 4 * g - 1)
    if j <= 12:
        x = x0 + sx * (j - 5)
        a.svg.append(
            f'<rect x="{x - 4}" y="{y - 4}" width="{sx * (13 - j) - 4}" height="57" rx="7" fill="none" stroke="{ink}" stroke-width="2.5"/>'
        )
for row in rows:
    n = int(row["n"])
    g = int(row["gap"])
    num = int(row["finite_slow"])
    den = int(row["finite_pairs"])
    x = x0 + sx * (n - 5)
    y = y0 + sy * (g - 1)
    col = (
        "#dfe9e9" if den == 0 else (navy if num == den else teal if num == 0 else rust)
    )
    a.tooltip(row["group"] + f" · finite {row['finite']} · measured {den} · slow {num}")
    a.rect(x, y, 131, 49, col, 4)
    txt = f"{num} / {den}" if den else "–"
    if int(row["finite"]) > den:
        txt += " *"
    a.text(x + 65.5, y + 32, txt, 19, "white" if den else muted, 600, "middle", True)
    a.close()
a.text(
    36,
    518,
    "A gap is the shorter cyclic distance between the minority turns. Blank cells have no primitive family with that length and gap.",
    16,
    muted,
)
a.text(
    36,
    549,
    "* One six-letter start stopped early. A dash marks an even-run family with no finite-status entry. All proof exclusions are separate.",
    16,
    muted,
)
a.text(
    36,
    580,
    "The line was chosen after examining these data. Steps at gaps 4 and 5 would occur beyond the longest word measured here.",
    16,
    muted,
)
a.save(folder / "boundary.svg")
