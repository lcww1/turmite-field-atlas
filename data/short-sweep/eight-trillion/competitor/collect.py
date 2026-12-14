"""Harvest chronological turn orders from two fixed, labelled collections."""

import csv
import gzip
import sys
from pathlib import Path

from transfer import identity

here = Path(__file__).resolve().parent
panel, prior = map(Path, sys.argv[1:])


def read(path):
    with gzip.open(path, "rt") if path.suffix == ".gz" else path.open() as f:
        return list(csv.DictReader(f))


def run():
    csv.field_size_limit(2000000)
    trials = {r["id"]: r["word"] for r in read(panel / "results/data/panel.csv")}
    first = panel / "records/landmark"
    log = {}

    def insert(source, name, w, turns):
        if w[0] == "R":
            turns = turns.translate(str.maketrans("LR", "RL"))
            w = w.translate(str.maketrans("LR", "RL"))
        key = identity(turns)
        if key not in log:
            log[key] = [source, name, w, turns]

    def add(source, name, w, path):
        a = read(path)
        insert(source, name, w, "".join(w[int(r["read"])] for r in a))

    add("blank", "61620", "LLRLRRLRLLLLRRRR", here / "period-1392.csv")
    add("target", "1716", "LLRLRRLRLRR", panel / "results/data/period.csv")
    files = sorted(first.glob("*.trace"))
    assert len(files) == 197
    for path in files:
        add("landmark", path.stem, trials[path.stem], path)
    print(len(log), "orders including prefix control and target")
    archived = read(prior / "comparisons.csv.gz") + read(prior / "extension.csv")
    assert sum(bool(r["turns"]) for r in archived) == 40724
    seen = set()
    for r in archived:
        word, turns = r["literal"], r["turns"]
        if not turns or turns in seen:
            continue
        seen.add(turns)
        insert("earlier", r["number"], word, turns)
    print(len(log), "orders including the previous 272-turn comparisons")
    raw = "source,id,word,turns\n" + "".join(
        ",".join(log[k]) + "\n" for k in sorted(log)
    )
    (here / "orders.csv.gz").write_bytes(gzip.compress(raw.encode(), mtime=0))


if __name__ == "__main__":
    run()
