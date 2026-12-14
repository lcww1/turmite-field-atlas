"""Build beside the study using the parent note's typography. Requires markdown-it-py."""
from pathlib import Path
from markdown_it import MarkdownIt

root = Path(__file__).resolve().parents[1]
repo = "https://github.com/lcww1/turmite-field-atlas"
location = "/main/studies/paired-growth/trillion-r10/"
parent = (root.parent / "index.html").read_text()
style = parent.split("<style>", 1)[1].split("</style>", 1)[0]
style = style.replace("143 SLOW GROWERS", "TEN-LETTER REPLAY")
article = MarkdownIt("commonmark").enable("table").render((root / "README.md").read_text())
article = article.replace("<table>", '<div class="scroll" tabindex="0"><table>').replace(
    "</table>", "</table></div>")
for name in ("METHODS.md", "design.md"):
    article = article.replace('href="' + name + '"', 'href="' + repo + '/blob' + location + name + '"')
page = f"""<!doctype html>
<html lang="en-GB"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>RLLLLRRRRR through one trillion moves · Turmite Field Atlas</title>
<style>{style}
h1+p+p{{font:1.25em/1.5 Georgia,serif;color:var(--ink);margin:1.2em 0}}
h1+p+p+p{{font:1em/1.6 system-ui,sans-serif}}
</style></head><body>
<header><nav aria-label="Study"><a href="../../../">← Turmite Field Atlas</a><a href="../">Paired growth</a><a href="waits.html">Waits</a><a href="crossings.html">Replay</a><a href="{repo}/tree{location}">GitHub</a></nav></header>
<main>{article}</main>
<footer><a href="../">Paired growth</a> · Liam Welsh · 14 December 2026</footer></body></html>
"""
(root / "index.html").write_text(page)
