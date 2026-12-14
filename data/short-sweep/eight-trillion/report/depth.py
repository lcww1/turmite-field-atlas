"""Draw the measured outer sites. One common lattice scale across all words and times."""

from pathlib import Path
import sys, json, csv, base64, zlib, struct
import numpy as np

here = Path(__file__).resolve().parent
base = (
    here.parent / "book/depth"
    if (here.parent / "book").is_dir()
    else here.parent / "depth"
)
sys.path.insert(0, str(base / "analysis/src"))
from outline import unpack


def png(buf):
    def field(n):
        return struct.pack(">I", n)

    def chunk(tag, v):
        return field(len(v)) + tag + v + field(zlib.crc32(tag + v))

    colours = bytes.fromhex("f5f8f6 6b8296 008272 c44a20 17374a")
    h, w = buf.shape
    data = b"".join(b"\0" + v.tobytes() for v in buf)
    raw = (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", field(w) + field(h) + bytes([8, 3, 0, 0, 0]))
        + chunk(b"PLTE", colours)
        + chunk(b"IDAT", zlib.compress(data, 9))
        + chunk(b"IEND", b"")
    )
    return "data:image/png;base64," + base64.b64encode(raw).decode()


def make(table):
    with open(table) as f:
        allrows = list(csv.DictReader(f))
    info = {}
    for r in allrows:
        w = r["rule"]
        info.setdefault(w, []).append(r)
    assert len(info) == 22
    arrays = {}
    for w, rows in info.items():
        for r in rows:
            h = int(r["horizon"])
            path = base / "analysis/checks" / f"{h}T" / w / "outer.xz"
            pts = unpack(path.read_bytes())
            assert len(pts) == int(r["outer"])
            arrays[w, h] = pts
    bound = max(np.abs(a).max() for a in arrays.values())
    rate = int(np.ceil(bound / 345 / 5)) * 5
    data = {}
    for w, rows in info.items():
        plane = np.zeros((740, 740), np.uint8)
        plane[369:372, 362:379] = plane[362:379, 369:372] = 4
        for r in rows:
            h = int(r["horizon"])
            x, y = (np.rint(arrays[w, h] / rate).astype(int)).T
            for i, j in [(0, 0), (1, 0), (0, 1), (1, 1)]:
                plane[370 - y + j, 370 + x + i] = {2: 1, 4: 2, 8: 3}[h]
        plane[707:711, 24 : 24 + round(10000 / rate)] = 4
        data[w] = dict(
            image=png(plane),
            cycle=rows[0]["orbit"],
            rows=[
                {
                    q: r[q]
                    for q in [
                        "area",
                        "before",
                        "beta",
                        "horizon",
                        "fill",
                        "scaled_change",
                        "error_fixed",
                        "error_pooled",
                        "error_own",
                        "error_decade",
                    ]
                }
                for r in rows
            ],
        )
    (here / "depth.json").write_text(
        json.dumps(data, ensure_ascii=True, separators=(",", ":"))
    )
    print(len(arrays), rate, "sites per pixel")


if __name__ == "__main__":
    make(
        Path(sys.argv[1])
        if len(sys.argv) > 1
        else base / "analysis/tables/endpoint.csv"
    )
