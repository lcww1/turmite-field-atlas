"""Native endpoint checks. Run from the depth study root, once per horizon."""

import csv, gzip, hashlib, shutil, sys, subprocess as sp
from pathlib import Path


def read(p):
    with open(p) as f:
        return list(csv.DictReader(f))


def run(h, source, bridge, *, target=None, only=None):
    assert h in (2, 4, 8)
    folder = Path(f"analysis/checks/{h}T") if target is None else target
    folder.mkdir(parents=True, exist_ok=True)
    for item in read("freeze/inputs.csv"):
        w = item["rule"]
        if only is not None and w != only:
            continue
        d = folder / w
        snap = source / (w + ".zstblocks")
        if (d / "shape.txt").exists():
            continue
        if h == 2:
            expected = item["sha256"]
        else:
            record = Path(f"runs/blocks/{w}-{h * 5}.txt")
            if not record.exists():
                continue
            info = record.read_text().splitlines()
            if info[0].split()[0] not in ("halfway", "complete"):
                continue
            expected = info[-1]
        d.mkdir(exist_ok=True)
        with snap.open("rb") as f:
            digest = hashlib.file_digest(f, "sha256").hexdigest()
        assert digest == expected
        rows = sp.check_output(["build/audit", w, snap], text=True).splitlines()
        r, t, n, rights, least, *end = rows[4].split()
        assert (r, int(t)) == (w, h * 10**12)
        hist = rows[5:]
        assert len(hist) == {2: 83, 4: 91, 8: 99}[h] and hist[-1].split()[:2] == [t, n]
        anchors = (Path("freeze/anchors") / w).read_text().splitlines()
        assert (
            hist[:83] == anchors[:83]
            and [v.split()[0] for v in hist[83:]] == anchors[83 : len(hist)]
        )
        (d / "audit.txt").write_text("\n".join(rows[:5]) + "\n")
        (d / "endpoint.txt").write_text(hist[-1] + "\n")
        if h > 2:
            assert info[0].split()[1:] == hist[-1].split()
            if h == 8:
                assert (
                    hist
                    == Path("runs/records", w + ".samples").read_text().splitlines()
                )
        for name in ("matches.csv", "seed.json"):
            shutil.copyfile(bridge / w / name, d / name)
        bwidth, bheight = map(int, hist[-1].split()[2:4])
        rectangle = (bwidth + 2) * (bheight + 2)
        tool = "build/frontier64" if rectangle > 2100000000 else "build/frontier"
        raw = sp.check_output([tool, w, snap])
        head, points = raw.split(b"\n", 1)
        clock, area, circ = head.decode().split()
        assert clock == t and area == n and points
        if h > 2:
            assert float(circ) == float(info[1])
        (d / "outer.txt.gz").write_bytes(
            gzip.compress(points, compresslevel=3, mtime=0)
        )
        (d / "shape.txt").write_text(
            " ".join([digest, circ, str(len(points.splitlines()))]) + "\n"
        )
        print(w, h, least, circ, len(points.splitlines()), flush=True)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    run(int(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3]))
