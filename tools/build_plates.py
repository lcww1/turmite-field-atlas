"""Render reading pages beside the original plates using the published catalogue."""
import argparse
from html import escape
import json
from pathlib import Path
import struct

ROOT = Path(__file__).resolve().parents[1]
SITE = "https://lcww1.github.io/turmite-field-atlas/"
RELATED = {
    5: ("studies/300t/", "Follow this rule to 300 trillion moves"),
    6: ("studies/300t/#bursts", "Explore eight more growth bursts"),
    18: ("data/blank-start-100000.csv", "Survey data (CSV)"),
    20: ("motion/Turmite-Frozen-Tour.gif", "Watch the frozen tour"),
    21: ("motion/Turmite-Stripe-Player.html", "Replay the stripe"),
    23: ("studies/short-sweep/", "Follow the short rules beyond the survey"),
    30: ("motion/Plate-30-Player.html", "Replay the three walks"),
    32: ("motion/Plate-32-Player.html", "Replay the shared path"),
    35: ("motion/Plate-35-Player.html", "Replay the translation"),
    36: ("motion/Plate-36-Five-Highways-Player.html", "Replay the five projections"),
}


def page(row):
    return Path(row["captioned_png"]).with_suffix(".html")


def render(rows, i):
    row = rows[i]
    number = row["plate"]
    # Plate 12 has four NUL separators between columns in the extracted text.
    transcript = row["plate_text"].strip().replace("\x00", "")
    lines = transcript.splitlines()
    # The catalogue wraps the introductory sentence(s) over one or two print lines.
    lead = lines[4] if lines[4].endswith(".") else " ".join(lines[4:6])
    if lines[3] != row["title"] or not lead.endswith("."):
        raise ValueError(f"Check the printed heading and caption on plate {number}")
    title, intro = escape(row["title"]), escape(lead)
    png = Path(row["captioned_png"])
    with (ROOT / png).open("rb") as stream:
        width, height = struct.unpack(">II", stream.read(24)[16:24])
    label = f"Plate {number:02d}"
    links = [f'<a href="{png.name}">Full-size plate (PNG)</a>',
             f'<a href="../{row["image_png"]}">Image panel (PNG)</a>']
    if number in RELATED:
        href, text = RELATED[number]
        links.append(f'<a href="../{href}">{text}</a>')
    rules = ""
    if row["literal_rules"]:
        words = " ".join(f"<code>{escape(w)}</code>" for w in row["literal_rules"])
        rules = f'<h2>Literal rules</h2><p class="words">{words}</p>'
    nav = []
    if i:
        nav.append(f'<a rel="prev" href="{page(rows[i-1]).name}">← Plate {number-1:02d}</a>')
    nav.append('<a href="../index.html#plates">All plates</a>')
    if i + 1 < len(rows):
        nav.append(f'<a rel="next" href="{page(rows[i+1]).name}">Plate {number+1:02d} →</a>')
    return f"""<!doctype html>
<html lang="en-GB">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{title} · {label} · Turmite Field Atlas</title>
<meta name="description" content="{intro}">
<link rel="canonical" href="{SITE}{page(row).as_posix()}">
<link rel="stylesheet" href="../atlas.css"><link rel="stylesheet" href="reading.css">
</head>
<body><a class="skip" href="#main">Skip to plate</a>
<header><div class="wrap bar"><a class="wordmark" href="../index.html">Turmite Field Atlas</a>
<nav aria-label="Plates">{" ".join(nav)}</nav></div></header>
<main class="wrap" id="main">
<p class="eyebrow">{label} · {escape(lines[1])}</p>
<h1>{title}</h1>
<p class="intro">{intro}</p>
<figure><a href="{png.name}"><img src="{png.name}" width="{width}" height="{height}" alt="{label} · {title}"></a>
<figcaption>{" ".join(links)}</figcaption></figure>
{rules}
<h2>Reading the image panel</h2>
<p>{escape(row["image_description"])}</p>
<p class="source">{escape(lines[-2])}</p>
<details><summary>Full plate text</summary><div class="transcript">{escape(transcript)}</div></details>
</main>
<footer><div class="wrap bar"><a href="../index.html#plates">Turmite Field Atlas · Gallery</a>
<a href="../data/plate-catalogue.json">Captions and source fingerprints (JSON)</a></div></footer>
</body></html>
"""


def build(check):
    rows = json.loads((ROOT / "data/plate-catalogue.json").read_text(encoding="utf-8"))
    gallery = (ROOT / "index.html").read_text(encoding="utf-8")
    for i, row in enumerate(rows):
        target = page(row)
        if row["plate"] != i + 1 or target.parent != Path("plates"):
            raise ValueError(f"Unexpected plate {target}")
        for link in (target.as_posix(), row["captioned_png"]):
            if f'href="{link}"' not in gallery:
                raise ValueError(f"Missing gallery link to {link}")
        content = render(rows, i).encode("utf-8")
        if check:
            if not (ROOT / target).is_file() or (ROOT / target).read_bytes() != content:
                raise SystemExit(f"Stale {target}. Run python3 tools/build_plates.py")
        else:
            (ROOT / target).write_bytes(content)
    print(f"Checked {len(rows)} plates and their gallery links.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    build(parser.parse_args().check)
