"""Finite from-blank panel, compact reference bands, and eventual path comparison."""

from pathlib import Path
from collections import Counter
import csv, gzip, hashlib, io, sys, subprocess
from certify import Block, cyclic
from replay import initial, replay
from tails import Tail, compare

if not __debug__:
    raise RuntimeError("assertions required")
base = Path(__file__).resolve().parent
data = base / "data"
original = (
    "LRLLLR LRLLLLR LRLLLRR LRLLLLLR LRLLLRRL LRLLLLRR LRLLLRRR LRLLLRRLRLL".split()
)
six = "LRLLLLR LRLLLRRL LRLLLLRR LRLLLRRR LRLLLRRLRLL LRLLLLLLLLRL".split()


def open_cases():
    return {23, 26, 31}


def selection():
    for w in original:
        yield w, 0, 64, 12
    for p, bound in [(1, 32), (2, 64)]:
        for n in range(10, bound + 1):
            if p == 1 and n in open_cases():
                continue
            yield cyclic(n, p + 1), p, 128, 8


def strip(box, pad):
    l, r, b, u = box
    for y in range(b - 2, u + 3):
        for x in range(l - 2, r + 3):
            if x < l + pad or x > r - pad or y < b + pad or y > u - pad:
                yield x, y


def content(grid):
    return hashlib.sha256(
        "".join(f"{x},{y},{grid[x, y]}\n" for x, y in sorted(grid)).encode()
    ).hexdigest()


def pack(word, p, h, pad, g, pose, offset):
    assert len(g) + 1 == pose[1] and sum(g.values()) == pose[0]
    assert all(
        pose[5] <= x <= pose[6] and pose[7] <= y <= pose[8] and z > 0
        for (x, y), z in g.items()
    )
    assert h == pose[8] and pose[4] == 0
    chunk = bytes(g.get(z, 0) for z in strip(pose[5:9], pad))
    return [
        word,
        len(word),
        p,
        (len(word) - p - 1 if p else ""),
        pad,
        *pose[:9],
        offset,
        len(chunk),
        content(g),
    ], chunk


def csvtext(labels, rows):
    a = io.StringIO()
    out = csv.writer(a, lineterminator="\n")
    out.writerow(labels.split())
    out.writerows(rows)
    return a.getvalue()


def put(root, name, labels, rows):
    (root / name).write_text(csvtext(labels, rows))


def rows(path):
    with path.open() as f:
        return list(csv.DictReader(f))


def snapshot(loader, target):
    payload = bytearray()
    records = []
    for word, p, h, pad in selection():
        g, pose = loader(word, p, h)
        entry, band = pack(word, p, h, pad, g, pose, len(payload))
        records.append(entry)
        payload += band
    put(
        target,
        "entrances.csv",
        "word n p K inset t A x y d west east south north offset length raw_sha256",
        records,
    )
    (target / "bands.gz").write_bytes(gzip.compress(bytes(payload), mtime=0))


def engine(build, w, p, h, force=False):
    f = build / "sample"
    if p == 0:
        g, observed = replay(w, h)
        return g, observed[-1][:9]
    if force:
        text = subprocess.check_output(
            [build / "trace", w, str(h), "40000000000", f, "save"], text=True
        )
        pose = list(map(int, text.splitlines()[-1].split(",")[:9]))
    else:
        report = subprocess.check_output(
            [build / "jump", str(len(w)), str(p), str(h), "5000000000", f], text=True
        )
        outcome = list(map(int, report.split(",")))
        assert outcome[:3] == [len(w), p, 0]
        pose = outcome[3:12]
    return initial(Path(str(f) + ".start.csv")), pose


def replay_panel(build, target, force=False):
    snapshot(lambda w, p, h: engine(build, w, p, h, force), target)
    assert (target / "entrances.csv").read_bytes() == (
        data / "entrances.csv"
    ).read_bytes()
    assert gzip.decompress((target / "bands.gz").read_bytes()) == gzip.decompress(
        (data / "bands.gz").read_bytes()
    )
    print(
        "Every archived raw board digest and clipped byte matched using",
        "individual moves" if force else "jump replay",
    )


def templates(root=data):
    payload = gzip.decompress((root / "bands.gz").read_bytes())
    off = 0
    for r, (w, p, h, pad) in zip(
        rows(root / "entrances.csv"), selection(), strict=True
    ):
        assert (r["word"], int(r["n"]), int(r["p"]), int(r["inset"])) == (
            w,
            len(w),
            p,
            pad,
        )
        assert r["K"] == (str(len(w) - p - 1) if p else "")
        pose = tuple(int(r[k]) for k in "t A x y d west east south north".split())
        assert h == pose[8] and int(r["offset"]) == off
        size = int(r["length"])
        grid = {
            z: v
            for z, v in zip(
                strip(pose[5:], pad), payload[off : off + size], strict=True
            )
            if v
        }
        off += size
        m = Block(w, grid, pose, pad, True)
        try:
            m.find(1)
        except ValueError:
            m.find(3)
        assert m.D == 4 * m.f * (m.W + m.H) - 8 * m.f - 4 and m.G == 4 * (m.W + m.H) + 4
        yield m
    assert off == len(payload)


def panel(root=data, target=None):
    models = []
    stats = []
    markers = []
    for m in templates(root):
        t = Tail(m)
        models.append(t)
        rec = m.summarize()
        stats.append((*rec, *([""] * (6 - m.f)), ",".join(map(str, t.stats))))
        for i, ((x, y, d, xs, ys, at, slope), g) in enumerate(
            zip(t.points, t.gaps, strict=True)
        ):
            markers.append(
                (m.w, i, at, slope, x, y, d, xs, ys, g.size(0), len(g.repeat))
            )
    all_checks, classes, aligned = compare(models)
    assert all(classes[x] == x for x in original)
    assert len(set(classes[x] for x in six)) == 6
    assert len(set(classes[x] for x in original + [cyclic(12, 2), cyclic(16, 2)])) == 10
    selected = [q for q in all_checks if q[0] in six and q[1] in six]
    assert len(selected) == 120 and Counter(r[3] for r in selected) == {
        "residue": 118,
        "inconsistent": 2,
    }
    links = []
    for t in models:
        links.append((t.w, t.f, classes[t.w]))
    counts = Counter(t.f for t in models)
    unique = Counter(t.f for t in models if classes[t.w] == t.w)
    if target:
        put(
            target,
            "blocks.csv",
            "word T A x y W H moves new extra increment top bottom east west sites comparisons support m0 m1 m2 m3 m4 m5 m6 limit_numerators",
            stats,
        )
        put(
            target,
            "markers.csv",
            "word idx offset offset_gain x y heading dx dy gap gap_gain",
            markers,
        )
        put(
            target,
            "aligned.csv",
            "first second marker shift start_first start_second quarter_turns dx dy",
            aligned,
        )
        put(target, "classes.csv", "word highest_raw representative", links)
        put(
            target,
            "six-comparisons.csv",
            "first second marker reason mismatch_gap",
            selected,
        )
    print(
        "Certified templates by highest raw read",
        dict(counts),
        "classes",
        dict(unique),
        "matching unordered pairs",
        len(aligned),
    )
    print(
        "Finite image comparisons",
        sum(row[16] for row in stats),
        "reasons",
        dict(Counter(r[3] for r in all_checks)),
    )
    print(
        "Clockwise representatives", [w for w, f, rep in links if w == rep and f == 4]
    )
    print("East representatives", [w for w, f, rep in links if w == rep and f == 6])
    return models, classes, aligned


if __name__ == "__main__":
    if len(sys.argv) > 1:
        dest = Path(sys.argv[1])
        dest.mkdir(exist_ok=True)
        if len(sys.argv) > 2:
            replay_panel(
                Path(sys.argv[2]),
                dest,
                len(sys.argv) > 3 and sys.argv[3] == "--literal",
            )
        panel(data, dest)
        for name in ["blocks", "markers", "aligned", "classes", "six-comparisons"]:
            fn = name + ".csv"
            assert (dest / fn).read_bytes() == (data / fn).read_bytes(), fn
    else:
        panel()
