"""Detect two straight staircases joined at a single corner. Audit every compatible natural wait."""

import concurrent.futures
import csv
import re
import subprocess
import sys
from pathlib import Path

D = ((0, 1), (1, 0), (0, -1), (-1, 0))
pattern = re.compile(r"((?:LLRR)+)LLLR((?:RLLR)+)RL")
flip = str.maketrans("RL", "LR")


def classify(word, raw, gap):
    if gap > len(raw):
        return None
    turns = "".join(word[int(c)] for c in raw[:gap])
    for label, trial in [("direct", turns), ("reflected", turns.translate(flip))]:
        m = pattern.fullmatch(trial)
        if m:
            return label, len(m[1]) // 4, len(m[2]) // 4


def records(folder, w):
    with open(folder / (w + ".events")) as f:
        rows = list(csv.reader(f))
    for j, row in enumerate(rows):
        s, t, x, y, h, l, r, b, u, _visited = map(int, row[:10])
        if s < 21 or s % 2 == 0:
            continue
        gap = int(rows[j + 1][1]) - t if j + 1 < len(rows) else None
        raw = row[10]
        found = classify(w, raw, gap) if gap else None
        yield (s, t, x, y, h, l, r, b, u, raw, int(rows[j - 1][1]), gap, found)


def plans(w):
    src = Path(sys.argv[1])
    dest = src / (w + ".plan")
    with dest.open("w") as f:
        for s, t, x, y, h, l, r, b, u, raw, last, gap, found in records(src, w):
            if not found:
                continue
            field = {}
            a, c, d = x, y, h
            for letter in raw[:gap]:
                col = int(letter)
                field.setdefault((a, c), col)
                d = (d + (1 if w[col] == "R" else -1)) % 4
                a += D[d][0]
                c += D[d][1]
            print(s, last, t, x, y, h, len(field), file=f)
            for (a, c), v in field.items():
                print(a, c, v, file=f)
    path = src / (w + ".transfers")
    if dest.stat().st_size:
        subprocess.run(["nice", "-n", "17", sys.argv[2], w, dest, path], check=True)
    else:
        path.write_text("")
    return w


if __name__ == "__main__":
    import time

    with open("data/roster.csv") as src:
        words = [r["atlas"] for r in csv.DictReader(src)]

    def ready(word):
        p = Path(sys.argv[1]) / (word + ".checks")
        return p.exists() and p.read_text().count("\n") == 5

    with concurrent.futures.ThreadPoolExecutor(max_workers=int(sys.argv[3])) as pool:
        jobs = []
        for w in words:
            while not ready(w):
                time.sleep(2)
            jobs.append(pool.submit(plans, w))
        for j, job in enumerate(jobs):
            print(j + 1, job.result(), flush=True)
