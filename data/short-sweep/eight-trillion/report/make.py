from pathlib import Path
import json, sys, csv, base64
from markdown_it import MarkdownIt

here = Path(__file__).resolve().parent
book = here.parent / "book" if (here.parent / "book").is_dir() else here.parent
sys.path.insert(0, str(book / "highway"))
from example import seed, construct


def get(name):
    return (here / name).read_text()


def inline(p):
    mime = {".png": "image/png", ".svg": "image/svg+xml"}[p.suffix]
    return f"data:{mime};base64," + base64.b64encode(p.read_bytes()).decode("ascii")


def rows(p):
    with p.open() as f:
        return list(csv.DictReader(f))


def render(text, nav, title, sub, out):
    md = MarkdownIt("commonmark", {"html": True}).enable("table")
    body = (
        md.render(text)
        .replace("<table>", '<div class="table"><table>')
        .replace("</table>", "</table></div>")
    )
    body = body.replace("<p>LAB</p>", get("lab.html"))
    scripts = get("lab.js").replace(
        "FAMILYSEEDS", json.dumps([seed(i)["cells"] for i in range(7)])
    )
    scripts = scripts.replace(
        "FAMILYTURNS", json.dumps([construct(i) for i in range(7)])
    )
    if (here / "depth.js").exists() and "depth-lab" in body:
        scripts += "\n" + get("depth.js").replace("DEPTHDATA", get("depth.json"))
    out.write_text(f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{title} · Turmite research</title><style>{get("styles.css")}</style></head>
<body><header><div class="wrap"><div class="kicker">Turmite research &nbsp; / &nbsp; Short rule sweep &nbsp; / &nbsp; December 2026</div>
<h1>{title}</h1><p>{sub}</p></div></header>
<nav aria-label="Contents">{nav}</nav><main>{body}</main><script>{scripts}</script></body></html>""")


if __name__ == "__main__" and "test" in sys.argv:
    render(
        "LAB",
        "",
        "The eight-letter highway",
        "Inspect the construction.",
        here / "lab-test.html",
    )

if __name__ == "__main__" and "short" in sys.argv:
    render(
        get("highway.md"),
        '<a href="#family">The result</a><a href="#construction">Try the construction</a>',
        "Infinitely many highways for one eight-letter ant",
        "How a competing route supplied the missing piece of a proof.",
        here / "Highway-construction.html",
    )
