"""Offline check of the data, including the 59 × 6 cross-engine state hashes."""

import csv, hashlib, json, gzip
from pathlib import Path
import transfer, independent, route, blank

base = Path(__file__).resolve().parent


def hashes():
    word = "LLRLRRLR"
    with (base / "golly.csv").open() as f:
        outcomes = list(csv.DictReader(f))
    seeds = json.load(gzip.open(base / "seeds.json.gz", "rt"))[word]
    assert len(outcomes) == 354 and {r["route"] for r in outcomes} == set(seeds)
    for number, (phase, d, marks) in seeds.items():
        rows = [r for r in outcomes if r["route"] == number]
        p = int(rows[0]["period"])
        assert len(rows) == 6 and [int(q["clock"]) for q in rows] == [
            1,
            p - 1,
            p,
            p + 1,
            2 * p,
            4 * p,
        ]
        cells = {(a, b): c for a, b, c in marks}
        x = y = t = 0
        for q in rows:
            assert q["word"] == word and tuple(
                map(int, (q["phase"], q["marks"], q["period"]))
            ) == (phase, len(marks), p)
            while t < int(q["clock"]):
                c = cells.get((x, y), 0)
                cells[x, y] = (c + 1) % 8
                d = (d + (1 if word[c] == "R" else -1)) % 4
                x += (0, 1, 0, -1)[d]
                y += (1, 0, -1, 0)[d]
                t += 1
            grid = sorted(
                [[a, b, c] for (a, b), c in cells.items() if c],
                key=lambda r: (r[1], r[0]),
            )
            state = dict(
                format="turmite-golly-state-v1",
                rule=word,
                head=[x, y, d, 1],
                step=t,
                cells=grid,
            )
            digest = hashlib.sha256(
                (
                    json.dumps(state, sort_keys=True, separators=(",", ":")) + "\n"
                ).encode("ascii")
            ).hexdigest()
            assert digest == q["hash"]
    print("All 354 Golly/CPU state digests checked.")


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run with assertions")
    import sys

    assert len(sys.argv) == 1
    a = route.inspect(base / "period-197076.csv.gz")
    assert (
        json.loads(json.dumps(a))
        == json.JSONDecoder().raw_decode((base / "descriptor-check.txt").read_text())[0]
    )
    with gzip.open(base / "orders.csv.gz", "rt") as f:
        csv.field_size_limit(1000000)
        orders = list(csv.DictReader(f))
    for p, name in [(197076, "21-3"), (1392, "61620")]:
        (q,) = [r for r in orders if r["id"] == name and len(r["turns"]) == p]
        with (
            gzip.open(base / "period-197076.csv.gz", "rt")
            if p == 197076
            else (base / "period-1392.csv").open() as f
        ):
            assert q["turns"] == "".join(
                q["word"][int(r["read"])] for r in csv.DictReader(f)
            )
    hashes()
    transfer.check()
    independent.audit()
    blank.verify()
