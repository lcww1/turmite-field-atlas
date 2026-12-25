"""Exact physical counters for the possible eight-pose marker circuit. No interpolation."""

import csv, struct, sys
from pathlib import Path
from itertools import pairwise
from collections import Counter
from blocks import data, ix, need, read, save, Path, SIZE, P, T1

sys.path.insert(0, "report/witness")
import outward

OLD = Path("../access-25T-20261224")
START = (48, 10, 0)
LOOP = [
    START,
    (47, 10, 3),
    (47, 9, 2),
    (46, 9, 3),
    (46, 8, 2),
    (47, 8, 1),
    (47, 9, 0),
    (48, 9, 1),
]
SITES = list(dict.fromkeys(p[:2] for p in LOOP))


def cuts():
    src = OLD / "work/both/early.bin"
    for r in read(OLD / "report/data/early-cuts.csv"):
        yield {k: int(r[k]) for k in ("t", "off", "x", "y", "h")} | dict(src=src)
    for k in range(3, 27):
        pref = (
            Path("work/run/walk")
            if k == 26
            else next(
                Path("..").glob(f"access-{k}T-*/report/raw/walk.csv")
            ).with_suffix("")
        )
        yield from data(pref)


def histories(sites):
    last = None
    for r in cuts():
        with open(r["src"], "rb") as f:
            f.seek(r["off"])
            b = f.read(SIZE * 16)
        need(
            len(b) == SIZE * 16 and sum(memoryview(b).cast("Q")[::2]) == r["t"], r["t"]
        )
        fields = tuple(struct.unpack_from("<QQ", b, 16 * ix(i)) for i in sites)
        row = r | dict(fields=fields)
        if last:
            need(last["t"] <= r["t"])
            if last["t"] == r["t"]:
                need(
                    last["fields"] == fields
                    and all(last[k] == r[k] for k in ("x", "y", "h"))
                )
            else:
                need(last["src"] == r["src"])
                for (a, b), (c, d) in zip(last["fields"], fields):
                    need(
                        (a == c and b == d) or (a < c and last["t"] <= d <= r["t"]),
                        r["t"],
                        a,
                        b,
                        c,
                        d,
                    )
                yield last, row
        else:
            need(r["t"] == 0)
        last = row


def show():
    for a, b in histories(SITES):
        if a["fields"] != b["fields"]:
            print(
                a["t"],
                b["t"],
                " ".join(str(x) for x, _ in b["fields"]),
                " ".join(
                    f"{i}={d}"
                    for i, ((q, _), (c, d)) in enumerate(zip(a["fields"], b["fields"]))
                    if q != c
                ),
            )


if __name__ == "__main__":
    show()
