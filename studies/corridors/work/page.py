from pathlib import Path
import csv, json, markdown

home = Path(__file__).resolve().parents[1]
article = markdown.markdown(
    (home / "theorem.md").read_text(),
    extensions=["markdown.extensions.tables", "markdown.extensions.toc"],
)
data = [
    [
        int(a["rule"]),
        int(a["clock"]),
        a["side"],
        int(a["level"]),
        int(a["radius"]),
        int(a["length"]),
    ]
    for a in csv.DictReader(open(home / "data/entrances.csv"))
]
data.sort(key=lambda a: (a[5], a[0], a[1]))
widget = (
    (home / "work/widget.html")
    .read_text()
    .replace("ENTRANCEDATA", json.dumps(data, separators=(",", ":")))
)
page = (
    (home / "work/view.html")
    .read_text()
    .replace("REPORT", article)
    .replace("<!-- inspector -->", widget)
)
page = page.replace("<table>", '<div class="scroll"><table>').replace(
    "</table>", "</table></div>"
)
(home / "index.html").write_text(page)
