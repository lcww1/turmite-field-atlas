"""Build the public reading view from the note and rule table using markdown-it-py."""

import csv
from pathlib import Path

from markdown_it import MarkdownIt

base = "https://github.com/lcww1/turmite-field-atlas/blob/main/studies/paired-growth/"
note = MarkdownIt("commonmark").enable("table").render(Path("README.md").read_text())
for target in [
    "code/",
    "lean/",
    "METHODS.md",
    "control/hypothesis.txt",
    "data/rules.csv",
    "data/later-windows.csv",
    "control/paired-crossings.csv",
]:
    note = note.replace('href="' + target, 'href="' + base + target)
note = note.replace("<table>", '<div class="scroll" tabindex="0"><table>').replace(
    "</table>", "</table></div>"
)
note = note.replace("<h2>How common is it?", '<h2 id="comparison">How common is it?')
note = note.replace("<h2>A proposed joint check", '<h2 id="replay">A proposed joint check')
note = note.replace("<h2>What the proof establishes", '<h2 id="proof">What the proof establishes')
with open("data/rules.csv") as f:
    records = list(csv.DictReader(f))
fields = [
    "tim",
    "atlas",
    "odd_arrivals",
    "strict_turns",
    "family",
    "family_two_writes",
    "family_longest_streak",
]
rows = []
for r in sorted(
    records, key=lambda r: (r["role"] != "control", -int(r["family_longest_streak"]), r["tim"])
):
    cells = "".join("<td>" + r[k] + "</td>" for k in fields)
    rows.append("<tr>" + cells + "</tr>")
table = (
    """
<details id="lookup"><summary>Browse all 143 rules in both conventions</summary>
<p>Through ten billion moves per rule. The first row is the control. The remaining rows are ordered by the longest run of consecutive two-write matches. Strict turns use the original inset of four.</p>
<div class="scroll" tabindex="0"><table><thead><tr><th>Tim</th><th>Atlas</th><th>Odd entries</th><th>Strict turns</th><th>Shape</th><th>Two writes</th><th>Streak</th></tr></thead>
<tbody>"""
    + "".join(rows)
    + "</tbody></table></div></details>"
)
note = note.replace("<h3>A 5,000", table + "<h3>A 5,000")
assert 'id="lookup"' in note and note.count("<table>") == 5
head = """<!doctype html>
<html lang="en-GB"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Two writes between long waits and fast crossings · Turmite Field Atlas</title>
<meta name="description" content="A conditional proof and CPU and GPU study of Tim McNamara’s 143 slow growers, with 48 later crossings in five selected rules.">
<style>
:root{--ink:#142b32;--leaf:#0f635b;--paper:#fbfaf5;--line:#cdd4cd}
*{box-sizing:border-box}
body{margin:0;background:var(--paper);color:var(--ink);font:1.1rem/1.65 system-ui,sans-serif}
header{background:var(--ink);color:var(--paper)}
nav,main,footer{width:min(91vw,830px);margin:auto}
nav{display:flex;flex-wrap:wrap;gap:.6rem 1.2rem;padding:1.2rem 0;font-size:.94rem}
nav a{color:inherit}
nav a:first-child{margin-right:auto;font-weight:700}
main{padding-top:clamp(2.5rem,6vw,5.5rem)}
main:before{content:"FIELD STUDY   /   143 SLOW GROWERS";font-size:.8rem;letter-spacing:.15em;color:var(--leaf);font-weight:bold}
h1,h2,h3{font-family:Georgia,serif;font-weight:500;line-height:1.13}
h1{font-size:clamp(2.4rem,6.1vw,4.8rem);margin:.45em 0}
h1+p,h1+p+p{margin:.3em 0;color:var(--leaf);font-size:1rem}
h1+p+p+p{font:1.28em/1.55 Georgia,serif}
h2{font-size:clamp(1.9rem,4vw,2.85rem);border-top:1px solid var(--line);padding-top:.9em;margin-top:1.5em}
h3{font-size:1.7rem}
strong{font-weight:680}
code{font: .91em ui-monospace,monospace;overflow-wrap:anywhere;background:#e9efeb;padding:.08em .2em}
a{color:var(--leaf);text-underline-offset:.2em;text-decoration-thickness:1px}
a:focus-visible,summary:focus-visible{outline:3px solid #ce7029;outline-offset:4px}
img{width:100%;height:auto;display:block;margin:2rem auto}
@media(min-width:1100px){img{width:120%;margin-left:-10%}}
.scroll{overflow:auto;margin:1.5em 0}
table{border-collapse:collapse;width:100%;font-size:.91rem;font-variant-numeric:tabular-nums}
th,td{text-align:left;padding:.65em .75em;border-bottom:1px solid var(--line)}
th{background:#e5eee7}
td code{white-space:nowrap}
details{padding:.85em 1.05em;border:1px solid var(--line);border-radius:7px;background:#fff}
details .scroll{max-height:62vh}
details th{position:sticky;top:0}
details td{text-align:right;font-family:monospace}
details td:nth-child(-n+2){text-align:left}
details tr:hover,details tbody tr:first-child{background:#eff4ee}
summary{cursor:pointer;font-weight:bold;color:var(--leaf)}
footer{margin:3rem auto;padding:1rem 0;border-top:1px solid var(--line);font-size:.95rem}
@media(max-width:580px){body{font-size:1rem}nav a:first-child{width:100%}td,th{padding:.45em}h1+p+p+p{font-size:1.17em}}
@media print{header,footer,details{display:none}body{font-size:10pt}img,table{break-inside:avoid}h2,h3{break-after:avoid}}
</style></head><body>
<header><nav aria-label="Sections"><a href="../../">← Turmite Field Atlas</a><a href="#proof">Proof</a><a href="#comparison">Results</a><a href="#replay">Joint check</a><a href="https://github.com/lcww1/turmite-field-atlas/tree/main/studies/paired-growth">GitHub</a></nav></header>
<main>
"""
Path("index.html").write_text(
    head
    + note
    + '</main><footer><a href="../../">Turmite Field Atlas</a> · Liam Welsh · 13 December 2026</footer></body></html>\n'
)
