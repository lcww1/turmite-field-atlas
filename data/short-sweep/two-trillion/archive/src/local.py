"""Compare chronological orders offline, then verify the universal seeds."""

import sys, csv, json, gzip, subprocess
from pathlib import Path


def least(s):
    a = s + s
    i, j, h, n = 0, 1, 0, len(s)
    while i < n and j < n and h < n:
        if a[i + h] == a[j + h]:
            h += 1
            continue
        if a[i + h] > a[j + h]:
            i = max(j + 1, i + h + 1)
        else:
            j = max(i + 1, j + h + 1)
        h = 0
    k = min(i, j)
    return a[k : k + n]


def canonical(s):
    k = (s + s).index(s, 1)
    w = s[:k]
    return min(least(w), least(w.translate(str.maketrans("LR", "RL"))))


base = Path(__file__).resolve().parent.parent


def load(p):
    with p.open() as f:
        return list(csv.DictReader(f))


def verify():
    seeds = json.loads((base / "entrances.json").read_text())
    for d in seeds:
        w = d["short"]
        cycle = "".join(d["prefix"][i] for i in d["read_indices"])
        expected = canonical(cycle)
        directory = next(base.glob("**/periods/" + w + ".csv")).parent.parent
        overview = next(
            q for q in load(directory / "data/overview.csv") if q["rule"] == w
        )
        for label in ["comparisons", "related", "extension"]:
            p = directory / ("data/" + label + ".csv")
            gz = p.with_suffix(".csv.gz")
            fn = gzip.open if gz.is_file() else open
            if not (gz.is_file() or p.exists()):
                continue
            n = hit = 0
            with fn(gz if gz.is_file() else p, "rt") as f:
                for q in csv.DictReader(f):
                    if q["target"] != w:
                        continue
                    n += 1
                    if not q["turns"]:
                        continue
                    t = q["turns"]
                    assert (t.count("R") - t.count("L")) % 4 == 0
                    same = canonical(t) == expected
                    assert same == (q["same_order"] == "True")
                    if same:
                        assert q["same_drawing"] == "True"
                        assert (
                            int(q["path"])
                            <= int(q["pose"])
                            <= int(q["full"])
                            <= int(q["probe"])
                        )
                        hit += 1
            if label == "comparisons":
                assert hit == int(overview["same_order"])
                assert n == int(overview.get("replayed", overview["eligible"]))
            print(w, label, n, "orders matching", hit)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O")
    subprocess.run(
        [sys.executable, Path(__file__).with_name("requirements.py")], check=True
    )
    verify()
