"""Construct the prospective panel using only identity fields from existing records."""

import csv
from collections import Counter
import gzip
import hashlib
import itertools
import json
import sys
from pathlib import Path

data = Path("data")
letters = str.maketrans("01", "LR")
mirror = str.maketrans("LR", "RL")


def read(path):
    with gzip.open(path, "rt") if path.suffix == ".gz" else path.open() as f:
        yield from csv.DictReader(f)


def digest(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()


def save(p, rows):
    with Path(p).open("w") as f:
        out = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator="\n")
        out.writeheader()
        out.writerows(rows)


def canonical(w):
    return min(v[k:] + v[:k] for v in (w, w.translate(mirror)) for k in range(len(v)))


def compile_inputs(src):
    tables = [
        ("entry/data/roster.csv", "word"),
        ("archive/data/comparisons.csv.gz", "literal"),
        ("archive/data/extension.csv", "literal"),
    ]
    for sub in ("", "depth1/", "panel2/", "panel3/"):
        tables.append(("archive/" + sub + "data/compatible.csv", "spelling"))
    for sub in ("panel2", "panel3"):
        tables.append(("archive/" + sub + "/data/related.csv", "number"))
    manifest = []
    excluded = set()
    for file, col in tables:
        path = src / file
        n = largest = 0
        for r in read(path):
            w = (
                r[col]
                if col != "number"
                else bin(int(r["number"]))[2:][::-1].translate(letters)
            )
            assert w and not set(w) - set("LR")
            n += 1
            largest = max(largest, len(w))
            w = w[: (w + w).index(w, 1)]
            if len(w) in (32, 35):
                excluded.add(canonical(w))
        manifest.append(
            dict(file=file, sha256=digest(path), field=col, rows=n, max_length=largest)
        )
    save(data / "sources.csv", manifest)
    (data / "exclude.txt").write_text("".join(w + "\n" for w in sorted(excluded)))
    ref = src / "archive/periods/LLRLRRLRLRR.csv"
    (data / "period.csv").write_bytes(ref.read_bytes())
    seed = next(
        v
        for v in json.loads((src / "archive/entrances.json").read_text())
        if v["period"] == 272
    )
    (data / "entrance.json").write_text(json.dumps(seed, indent=2) + "\n")
    print("length matched exclusions", len(excluded))


def prepare(w, s, turns):
    p = s["period"]
    m = len(w)
    h = s["heading"]
    x = y = 0
    start = {(a, b): i % m for a, b, i in s["cells"]}
    end = start.copy()
    support = set()
    for j, a in enumerate(turns):
        site = x, y
        support.add(site)
        old = end.get(site, 0)
        assert old == s["read_indices"][j] % m and w[old] == a
        end[site] = (old + 1) % m
        h = (h + (1 if a == "R" else -1)) % 4
        x += (0, 1, 0, -1)[h]
        y += (1, 0, -1, 0)[h]
    assert (x, y, h) == (s["dx"], s["dy"], s["heading"]) == (2, 2, 0)
    assert len(turns) == p and (turns * 2).index(turns, 1) == p
    for a, b in set(start) | {(i - x, j - y) for i, j in end}:
        if any(a - i == b - j and a >= i and (a - i) % 2 == 0 for i, j in support):
            assert start.get((a, b), 0) == end.get((a + x, b + y), 0)


def build():
    s = json.loads((data / "entrance.json").read_text())
    turns = "".join(s["short"][int(q["read"])] for q in read(data / "period.csv"))
    assert s["prefix"] == "LLRLRRLRL" and s["H"] == 9 and len(turns) == 272
    assert (
        min(
            k
            for k in range(1, 273)
            if len(
                {
                    (v * 2)[j : j + k]
                    for j in range(272)
                    for v in (turns, turns.translate(mirror))
                }
            )
            == 544
        )
        == 29
    )
    reject = set((data / "exclude.txt").read_text().splitlines())
    panel = []
    draws = []
    n = 0
    for i in itertools.count():
        token = hashlib.sha256(f"TFA-272-20261213/{i}".encode()).digest()
        parent = s[
            "prefix"
        ] + f"{int.from_bytes(token[:3], 'big') >> 1:023b}".translate(letters)
        suffixes = [f"{j:03b}".translate(letters) for j in range(8)]
        words = [parent + suf for suf in suffixes]
        group = [parent] + words
        identities = {canonical(w) for w in group}
        accepted = (
            all(w not in (w + w)[1:-1] for w in group)
            and len(identities) == 9
            and not identities & reject
        )
        draws.append(dict(counter=i, parent=parent, accepted=int(accepted)))
        if not accepted:
            continue
        n += 1
        reject.update(identities)
        for j, w in enumerate(words):
            prepare(w, s, turns)
            code = w if w[-1] == "R" else w.translate(mirror)
            num = sum((a == "R") << k for k, a in enumerate(code))
            panel.append(
                dict(
                    id=f"{n:02}-{j}",
                    parent=n,
                    prefix=parent,
                    suffix=suffixes[j],
                    word=w,
                    number=num,
                    full_check=int(n % 4 == 1),
                )
            )
        if n == 48:
            break
    return panel, draws, turns


if __name__ == "__main__":
    if len(sys.argv) > 1:
        compile_inputs(Path(sys.argv[1]))
    panel, draws, turns = build()
    save(data / "panel.csv", panel)
    save(data / "draws.csv", draws)
    (data / "turns.txt").write_text(turns + "\n")
    print(
        len(draws),
        "draws",
        len(panel),
        "rows",
        sum(q["full_check"] for q in panel),
        "prespecified checks",
    )
