"""Post hoc sensitivity to the census board and the earlier coverage ledger."""

from collections import defaultdict, Counter
from pathlib import Path
from statistics import fmean
import csv, io, sys
from select_panel import phases

root = Path(__file__).resolve().parent.parent


def read(file):
    with (root / file).open() as f:
        return list(csv.DictReader(f))


def byword(file):
    return {q["word"]: q for q in read(file)}


def emit(name, rows):
    s = io.StringIO()
    writer = csv.DictWriter(s, fieldnames=rows[0].keys(), lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    p = root / ("derived/" + name + ".csv")
    if "--check" in sys.argv:
        assert p.read_text() == s.getvalue(), name
    else:
        p.write_text(s.getvalue())


def family(w):
    return min(phases(w))


words = byword("derived/classes.csv")
panel = byword("data/panel.csv")
gaps = byword("data/gaps.csv")
older = byword("data/sides.csv")
ledger = byword("data/ledger.csv")
obs = {(q["word"], int(q["t"])): q for q in read("data/samples.csv")}


def in_grid(row, width):
    # Source grid centre index width//2, x east y south. The left-first mirror
    # reverses x, and the north-positive coordinates reverse y.
    lo, hi = 1 - width // 2, width // 2
    return all(lo <= int(row[d]) <= hi for d in ["xmin", "xmax", "ymin", "ymax"])


audit = []
sizes = {8: 8192, 9: 16384, 10: 32768, 11: 32768}
for w, q in words.items():
    if q["status"] == "highway":
        continue
    flags = {f"fits_{k}": int(in_grid(obs[w, 10**k], z)) for k, z in sizes.items()}
    audit.append(
        dict(
            word=w,
            study=q["study"],
            family=q["family"],
            status=q["status"],
            prior=q["prior"],
            basis=q["basis"],
            **flags,
            staged=min(flags.values()),
        )
    )
emit("board", audit)
for study in ("panel", "repair"):
    xs = [q for q in audit if q["study"] == study]
    print(
        study,
        "board failures by first stage",
        Counter(
            next((k for k in sizes if not q["fits_" + str(k)]), "none") for q in xs
        ),
    )
    print(
        study,
        "final board misses",
        Counter(q["basis"] or q["prior"] for q in xs if not q["fits_11"]),
    )


def summarize(tag, names):
    g = defaultdict(dict)
    for w in names:
        label = words[w]["status"] if w in words else older[w]["status"]
        assert label in ("slow", "growing")
        g[family(w)][w] = label
    mixed = []
    eligible = 0
    slow = 0
    pred = []
    pair = 0
    discord = 0
    for cycle, v in sorted(g.items()):
        counts = Counter(v.values())
        eligible += len(v) >= 2
        slow += counts["slow"]
        pair += len(v) * (len(v) - 1) // 2
        discord += counts["slow"] * counts["growing"]
        if len(counts) > 1:
            mixed.append(cycle)
        if cycle in ref and len(v) >= 2:
            anchor = min(v, key=lambda w: int(panel[w]["rank"]))
            pred.append(fmean(v[w] == v[anchor] for w in v if w != anchor))
    result = dict(
        scope=tag,
        walks=len(names),
        slow=slow,
        growing=len(names) - slow,
        families=len(g),
        eligible=eligible,
        mixed=len(mixed),
        pairs=pair,
        discordant=discord,
        mixed_names=" ".join(mixed),
        mean_reference_score=format(fmean(pred), ".8f") if pred else "",
    )
    print(
        tag,
        len(names),
        "families",
        len(g),
        "eligible",
        eligible,
        "mixed",
        len(mixed),
        mixed,
    )
    return result


ref = {family(w) for w in panel}
cluster = [q for q in audit if q["study"] == "panel"]
joined = [q["word"] for q in audit if q["study"] == "repair"]
ys = [
    summarize("panel_all_physical", [q["word"] for q in cluster]),
    summarize("panel_final_board", [q["word"] for q in cluster if q["fits_11"]]),
    summarize("panel_staged_boards", [q["word"] for q in cluster if q["staged"]]),
    summarize(
        "panel_prior_finite", [q["word"] for q in cluster if q["prior"] == "finite"]
    ),
    summarize("prior_702", list(older)),
    summarize("prior_plus_completed_repairs", list(older) + joined),
]
items = []
for w, q in ledger.items():
    kind = (
        "supported" if q["status"] in ("external", "replay", "atlas") else q["status"]
    )
    assert kind in ("supported", "finite", "excluded")
    source = "earlier" if w in older else "repair" if w in gaps else "other"
    assert (source == "repair") == (kind == "finite" and w not in older)
    status = (
        older[w]["status"] if w in older else words[w]["status"] if w in gaps else ""
    )
    items.append(
        dict(
            word=w,
            family=family(w),
            kind=kind,
            exclusion=q["exclusion"],
            source=source,
            status=status,
        )
    )
assert len(items) == 747
emit("coverage", items)
print(
    "Covered denominator",
    Counter((q["kind"], q["source"], q["exclusion"], q["status"]) for q in items),
)
for group in ("earlier", "all"):
    subset = [
        q
        for q in items
        if q["source"] != "other"
        and q["status"] != "highway"
        and (group == "all" or q["source"] == "earlier")
    ]
    ys.append(summarize("9_10_" + group, [q["word"] for q in subset]))
    ys.append(
        summarize(
            "9_10_finite_" + group, [q["word"] for q in subset if q["kind"] == "finite"]
        )
    )
emit("selection", ys)
