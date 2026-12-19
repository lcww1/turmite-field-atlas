"""Build the Pages sitemap from public HTML links, without executing JavaScript."""
import argparse
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import quote, unquote, urljoin, urlsplit
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
SITE = "https://lcww1.github.io/turmite-field-atlas/"


class Links(HTMLParser):
    def __init__(self, page):
        super().__init__()
        self.targets = set()
        self.url = SITE + page
        self.feed((ROOT / page).read_text(encoding="utf-8"))
        self.close()

    def handle_starttag(self, tag, attrs):
        href = dict(attrs).get("href")
        if tag != "a" or not href:
            return
        url = urlsplit(urljoin(self.url, href))._replace(query="", fragment="").geturl()
        if not url.startswith(SITE):
            return
        path = unquote(url[len(SITE):])
        if url.endswith("/"):
            path += "index.html"
        if path.endswith(".html"):
            if not (ROOT / path).resolve().is_relative_to(ROOT) or not (ROOT / path).is_file():
                raise ValueError(f"Invalid link on {self.url}: {href}")
            self.targets.add(path)


def sitemap():
    # Follow links instead of globbing archived HTML, templates and source files.
    seen = set()
    pending = {"index.html"}
    while pending:
        page = pending.pop()
        seen.add(page)
        pending.update(Links(page).targets - seen)

    required = {p.relative_to(ROOT).as_posix() for p in (ROOT / "plates").glob("*.html")}
    if required - seen:
        raise ValueError(f"Missing HTML links to {sorted(required - seen)}")

    root = ET.Element("urlset", xmlns="http://www.sitemaps.org/schemas/sitemap/0.9")
    for page in ["index.html", *sorted(seen - {"index.html"})]:
        location = page.removesuffix("index.html") if Path(page).name == "index.html" else page
        entry = ET.SubElement(root, "url")
        ET.SubElement(entry, "loc").text = SITE + quote(location)
    ET.indent(root)
    return ET.tostring(root, encoding="utf-8", xml_declaration=True) + b"\n"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    target = ROOT / "sitemap.xml"
    content = sitemap()
    if args.check:
        if not target.is_file() or content != target.read_bytes():
            raise SystemExit("Stale sitemap.xml. Run python3 tools/build_sitemap.py")
    else:
        target.write_bytes(content)
    print(f"Mapped {content.count(b'<loc>')} pages.")
