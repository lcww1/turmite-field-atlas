"""Measured, unmodified walks. The CSV selects one start per observed end pair."""

import csv
from pairs import *


def check():
    with (P / "examples.csv").open() as src:
        for r in csv.DictReader(src):
            f = field(int(r["first"]))
            trips, start, end, n = replay(f)
            require([len(tr) for tr in trips] == list(map(int, r["lengths"].split())))
            require(
                [start, end, n]
                == [int(r[k]) for k in ("initial", "final", "forced_squares")]
            )
            require(sum(map(len, trips)) + int(r["first"]) == int(r["after"]))
            require(len(home(f)) == int(r["next_length"]))
            print(
                "Measured",
                r["first"],
                "twelve lengths",
                r["lengths"],
                "then",
                n,
                "right squares from",
                divmod(end, 10),
            )


if __name__ == "__main__":
    check()
