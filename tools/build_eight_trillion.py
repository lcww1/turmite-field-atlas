"""Build the live follow-up from the portable study, preserving the archived sources."""
import argparse
import csv
from hashlib import sha256
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data/short-sweep/eight-trillion"
SITE = ROOT / "studies/short-sweep/eight-trillion"
PROOF = "https://github.com/lcww1/turmite-lean/tree/b778a82591a37b917489a9938c323fc2fde68c0d/studies/eight-trillion"
ATLAS = "https://lcww1.github.io/turmite-highway-atlas/"
BASE = "https://github.com/lcww1/turmite-field-atlas"
FILES = "../../../data/short-sweep/eight-trillion/"
END = "depth/analysis/tables/endpoint.csv"


def table(path):
    with path.open(newline="", encoding="utf-8") as fp:
        return list(csv.DictReader(fp))


def verify():
    for line in (DATA / "SHA256SUMS").read_text().splitlines():
        digest, name = line.split("  ", 1)
        if sha256((DATA / name).read_bytes()).hexdigest() != digest:
            raise ValueError(name)
    records = table(DATA / END)
    previous = table(DATA.parent / "two-trillion/forecast/analysis/tables/endpoint.csv")
    eligible = {r["rule"] for r in previous if r["regime"] == "compact"}
    cycles = {}
    for r in table(DATA.parent / "rules.csv"):
        if r["rule"] in eligible:
            cycles.setdefault(r["orbit"], []).append(r["rule"])
    chosen = {min(group, key=lambda w: sha256(w.encode()).digest()) for group in cycles.values()}
    assert len(eligible) == 91 and len(chosen) == 22 and len(records) == 66
    assert {(r["rule"], int(r["horizon"])) for r in records} == {
        (w, t) for w in chosen for t in (2, 4, 8)}
    for r in records:
        assert r["regime"] == "compact" and int(r["clock"]) == int(r["horizon"]) * 10**12
        assert r["rule"] in cycles[r["orbit"]]
    import zipfile
    with zipfile.ZipFile(SITE / "evidence.zip") as archive:
        names = {p.relative_to(DATA).as_posix() for p in DATA.rglob("*") if p.is_file()}
        assert {"Turmite-sweep/" + name for name in names} == {
            f.filename for f in archive.infolist() if not f.is_dir()}
        for name in names:
            assert archive.read("Turmite-sweep/" + name) == (DATA / name).read_bytes(), name


def repository(path):
    kind = "blob" if "." in path.split("/")[-1] else "tree"
    return f"{BASE}/{kind}/main/data/short-sweep/eight-trillion/{path}"


def render():
    html = (DATA / "Turmite-sweep-findings.html").read_text()
    def insert(old, new):
        nonlocal html
        if html.count(old) != 1:
            raise ValueError(old)
        html = html.replace(old, new)
    insert("· Turmite research</title>", "· Eight trillion moves · Turmite Field Atlas</title>")
    insert("Turmite research &nbsp; / &nbsp; Short rule sweep &nbsp; / &nbsp; December 2026",
           '<a href="../../../">Turmite Field Atlas</a> &nbsp; / &nbsp; <a href="../">Short-rule sweep</a> &nbsp; / &nbsp; Eight trillion moves')
    insert("</style>", """header a{color:inherit}.evidence{background:var(--soft);border-left:4px solid var(--sea);padding:12px 18px;font-size:.95rem;line-height:1.85;max-width:100%;overflow-wrap:anywhere}
.evidence a{font-weight:600}#depth-lab{scroll-margin-top:12px}</style>""")
    links = {
        "summary": [("../#lookup", "Find a word"), ("../two-trillion/", "Two trillion moves"),
                    ("evidence.zip", "Download evidence (ZIP)"), (repository(""), "Browse source"),
                    (PROOF, "Lean proofs")],
        "squares": [(repository("squares/data/entrances.csv"), "83 entrances"),
                    (PROOF + "/theory", "Waiting times"), (PROOF + "/cubic", "Cubic clock"),
                    (PROOF + "/twelve", "12-letter proof"), (PROOF + "/sixteen", "16-letter proof"),
                    (ATLAS + "coverage.html#LRLLLLLLLLLLLLRL", "Coverage record")],
        "entry": [(repository("entry/REGISTRATION.md"), "Design"), (FILES + "entry/outcomes.csv", "384 outcomes (CSV)"),
                  (repository("entry/exits.md"), "Selected traces"),
                  (repository("entry/long-period"), "197,076-turn witness"),
                  (repository("competitor"), "Transfer tests"), (ATLAS + "sweep.html#entry", "Highway Atlas")],
        "family": [(PROOF + "/highway", "Lean construction"), (repository("highway/examples"), "Example starts"),
                   (ATLAS + "index.html#LLRLRRLR", "Compare the blank start")],
        "census": [("../../paired-growth/", "Earlier paired crossings"), (repository("census/report.md"), "Methods"),
                   (FILES + "census/derived/census.csv", "115 phases (CSV)"),
                   (FILES + "census/followup/endpoints.csv", "Longer checks (CSV)")],
        "forecast": [(repository("depth/freeze/PLAN.md"), "Frozen plan"), (FILES + END, "All 66 endpoints (CSV)"),
                     (FILES + "depth/analysis/tables/scores.csv", "Forecast errors (CSV)"),
                     (repository("depth/analysis/reserve"), "69 reserved phases")],
        "limits": [("evidence.zip", "Download evidence (ZIP)"), ("evidence.sha256", "SHA-256"),
                   (repository("README.md"), "Reproduce the results"), ("../", "Return to the sweep")]
    }
    for section, items in links.items():
        start = html.index(f'<section id="{section}">')
        end = html.index("</section>", start)
        panel = " · ".join(f'<a href="{url}">{label}</a>' for url, label in items)
        html = html[:end] + f'<p class="evidence">{panel}</p>\n' + html[end:]
    insert("</body>", """<script>
(() => {
  const word = new URLSearchParams(location.search).get('rule');
  const menu = document.getElementById('choose');
  if (word && Array.from(menu.options).some(o => o.value === word)) {
    menu.value = word;
    menu.dispatchEvent(new Event('change'));
  }
})();
</script></body>""")
    insert("The other 69 phases remain available as a separate check.",
           'The <a href="../replication/">separate test of the other 69</a> subsequently found a highway and reversed the forecast ranking.')
    start = html.index('<p><strong>The depth experiment met its replication threshold.')
    end = html.index('</p>', start) + 4
    insert(html[start:end], '<p><strong>The original 22 met the threshold for running the replication.</strong> The other 69 came from 21 of those cycles. On the 67 compact finishers, pooling beat the fixed exponent by 0.0682 percentage points. <a href="../replication/#forecast">Compare the two results</a> or <a href="../replication/#exit">inspect the 1,580-move highway</a>.</p>')
    insert('<section id="forecast">', '<section id="forecast"><p class="evidence"><a href="../replication/">New results from the other 69 phases</a> · <a href="../replication/#growth">The gap-four test</a></p>')
    return html


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    if not __debug__:
        raise SystemExit("Use Python with assertions enabled")
    verify()
    digest = sha256((SITE / "evidence.zip").read_bytes()).hexdigest()
    for filename, content in [("index.html", render()), ("evidence.sha256", digest + "  evidence.zip\n")]:
        target = SITE / filename
        if args.check:
            if target.read_bytes() != content.encode():
                raise SystemExit(f"Regenerate {filename}")
        else:
            target.write_bytes(content.encode())
    print("Verified the 22 selected words, 66 endpoints, study files and download.")
