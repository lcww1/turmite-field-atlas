import csv, gzip, sys, subprocess
from collections import defaultdict
from pathlib import Path
from math import gcd

target = Path(sys.argv[4])
maps = Path(sys.argv[1])
hw = Path(sys.argv[2])
mc = Path(sys.argv[3])
sys.path.insert(0, str(hw / "tools"))
from shape_geometry import vertices, shape_word, edge_pattern
from build_shape_index import digest, draw_id


def load(p):
    with p.open() as f:
        return list(csv.DictReader(f))


def put(p, out):
    if not out:
        return
    with p.open("w") as f:
        w = csv.DictWriter(f, fieldnames=out[0], lineterminator="\n")
        w.writeheader()
        w.writerows(out)


def mirror(w):
    return w.translate(str.maketrans("LR", "RL"))


def first(w):
    return w if w.startswith("L") else mirror(w)


def word(n):
    return format(n, "b")[::-1].translate(str.maketrans("01", "LR"))


def multiple(w, k):
    return (w * k)[:k]


def number(w):
    if w[-1] == "L":
        w = mirror(w)
    return sum((k == "R") << i for i, k in enumerate(w))


db = load(hw / "data/shape-members.csv")
coverage = {r["rule"]: r for r in load(hw / "data/coverage/rules.csv")}
with (
    mc / "experiments/archive/2026-10-highway-preconditions/results/seeds.tsv"
).open() as f:
    tim = list(csv.DictReader(f, delimiter="\t"))
out = []
needed = defaultdict(set)
lookup = {}
details = []
variants = []
for p in sorted((target / "periods").glob("*.csv")):
    w = p.stem
    trace = load(p)
    t = "".join(w[int(r["read"])] for r in trace)
    raw = vertices(t)
    dx, dy = raw[-1]
    a, b = sorted(map(abs, (dx, dy)), reverse=True)
    wind = abs(t.count("R") - t.count("L")) // 4
    k = gcd(a, b)
    visit = defaultdict(list)
    for j, (x, y) in enumerate(raw[:-1]):
        u = x * dx + y * dy
        v = dx * y - dy * x
        visit[(v, u % (dx * dx + dy * dy))].append((-u, j, t[j]))
    read = ["".join(z[2] for z in sorted(l)) for l in visit.values()]
    h = max(map(len, read))
    pref = multiple(w, h)
    assert all(pref.startswith(z) for z in read)
    pat = edge_pattern(t)
    tid = digest(shape_word(t))
    sid = draw_id(pat)
    assert len(t) == len(shape_word(t))
    rep = dict(
        rule=w,
        number=number(w),
        period=len(t),
        abs_major=a,
        abs_minor=b,
        winding_abs=wind,
        prefix=pref,
        H=h,
        sites=len(read),
        edges=len(pat[2]),
        illustrated_same_order=" ".join(
            r["rule"] for r in db if r["traversal_id"] == tid
        ),
        illustrated_same_drawing=" ".join(
            r["rule"] for r in db if r["shape_id"] == sid
        ),
        mc_order=" ".join(
            r["rule"] for r in tim if shape_word(r["highway_word"]) == shape_word(t)
        ),
        mc_drawing=" ".join(
            r["rule"] for r in tim if edge_pattern(r["highway_word"]) == pat
        ),
    )
    out.append(rep)
    lookup[w] = t
    for i in range(1, h + 1):
        u = pref[:i]
        if multiple(u, h) == pref and u not in (u + u)[1:-1]:
            variants.append(
                dict(
                    target=w,
                    spelling=u,
                    number=number(u),
                    atlas=coverage.get(u, {}).get("status", ""),
                )
            )
    print(rep)
for r in out:
    w = r["rule"]
    a = r["abs_major"]
    b = r["abs_minor"]
    for z in range(1, 10000000 // r["period"] + 1):
        needed[r["period"] * z, a * z, b * z, r["winding_abs"] * z].add(w)
descs = {}
details = []
for f in ["highways.csv.gz", "highways_hist.csv.gz"]:
    hist = f.startswith("highways_hist")
    with gzip.open(maps / f, "rt") as fp:
        for count, row in enumerate(fp, 1):
            n, q, x, y, wind = map(int, row.split()[:5])
            key = q, x, y, abs(wind)
            if key not in needed:
                continue
            links = needed[key]
            for w in links:
                details.append(
                    dict(
                        rule=w,
                        source=f,
                        entry=n,
                        period=q,
                        major=x,
                        minor=y,
                        winding=wind,
                        descriptor=row.split()[-1] if hist else n,
                    )
                )
            if not hist:
                descs[n] = (links, q, x, y, wind)
    print(f, count)
put(target / "data/descriptors.csv", details)
put(target / "data/compatible.csv", variants)
Path("work/descriptors.txt").write_text("".join(str(i) + "\n" for i in sorted(descs)))
with open("work/eligible.txt", "w") as f:
    g = subprocess.Popen(["gzip", "-dc", maps / "510M.csv.gz"], stdout=subprocess.PIPE)
    subprocess.run(["work/eligible"], stdin=g.stdout, stdout=f, check=True)
    assert g.wait() == 0
records = []
for i in out:
    w = i["rule"]
    ids = [
        (int(n), int(c))
        for n, c in (s.split() for s in open("work/eligible.txt"))
        if w in descs[int(c)][0]
    ]
    ok = [(n, c) for n, c in ids if multiple(first(word(n)), i["H"]) == i["prefix"]]
    print(w, len(ids), len(ok), ok[:10], flush=True)
    i.update(
        descriptor_count=sum(w in d[0] for d in descs.values()),
        hist_count=sum(
            q["rule"] == w and q["source"].startswith("highways_hist") for q in details
        ),
        assigned=len(ids),
        eligible=len(ok),
    )
    i["replayed"] = min(120, len(ok))
    for n, c in ok[:120]:
        _, p, x, y, wind = descs[c]
        run = subprocess.run(
            [
                "work/shape_replay",
                str(n),
                str(p),
                str(x),
                str(y),
                str(wind),
                "200000000",
            ],
            capture_output=True,
            text=True,
        )
        rec = dict(
            target=w,
            number=n,
            literal=word(n),
            assignment=c,
            same_order="",
            same_drawing="",
            probe="",
            path="",
            pose="",
            full="",
            turns="",
        )
        if run.returncode:
            print("probe failed", n, run.stderr)
            records.append(rec)
            continue
        t, dx, dy, turns = run.stdout.split()
        same = shape_word(lookup[w]) == shape_word(turns)
        draw = edge_pattern(lookup[w]) == edge_pattern(turns)
        rec.update(probe=t, turns=turns, same_order=same, same_drawing=draw)
        if same:
            rep = subprocess.run(
                [
                    "work/replay",
                    word(n),
                    str(i["period"]),
                    str(int(dx) * i["period"] // p),
                    str(int(dy) * i["period"] // p),
                    t,
                ],
                capture_output=True,
                text=True,
                check=True,
            )
            _, path, pose, full = rep.stderr.split()
            rec.update(path=path, pose=pose, full=full)
        records.append(rec)
    i.update(
        same_order=sum(d["target"] == w and d["same_order"] == True for d in records),
        failed=sum(d["target"] == w and d["probe"] == "" for d in records),
    )
print("matched", len(records))
put(target / "data/overview.csv", out)
put(target / "data/comparisons.csv", records)
