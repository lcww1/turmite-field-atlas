"""Render the self-contained research note with Python-Markdown."""

import csv
import json
from pathlib import Path
import markdown

root = Path(__file__).resolve().parent


def read(name):
    return (root / name).read_text(encoding="utf-8")


records = list(csv.reader(read("competition.csv").splitlines()))
assert len(records) == 1786 and all(len(row) == len(records[0]) for row in records)
data = json.dumps(records, separators=(",", ":")).replace("<", r"\u003c")
detail = {}
for name in ("site12.csv", "parallel.csv", "before.csv"):
    for row in csv.DictReader(read(name).splitlines()):
        detail.setdefault(row["preparation"], {}).update(row)
assert len(detail) == 42
panel = (
    read("inspector.html").replace("DATA", data).replace("DETAIL", json.dumps(detail))
)
article = markdown.markdown(
    read("README.md"),
    extensions=[
        "markdown.extensions.tables",
        "markdown.extensions.toc",
        "markdown.extensions.sane_lists",
    ],
)
article = article.replace("<table>", '<div class="scroll"><table>').replace(
    "</table>", "</table></div>"
)
assert article.count("<!-- inspector -->") == 1
article = article.replace("<!-- inspector -->", panel)
doc = read("layout.html").replace("REPORT", article)
(root / "index.html").write_text(doc, encoding="utf-8")
