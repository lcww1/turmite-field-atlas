"""Blank-start tests and a repaired, still artificial, 588-move control."""

import outward as o
from lift import load
import csv, sys
from pathlib import Path
from feeding import home, ix, require
from chain import MARK, ring


def column(f, x):
    return sum(f[ix(x, y)] * (1 if y % 2 == 0 else -1) for y in range(76)) % 10


def bad(f):
    return {x: column(f, x) for x in range(-54, 77, 2) if x and column(f, x)}


def variants():
    oldA, oldB = o.EDIT_A, o.EDIT_B
    try:
        for case in ["original", "repair", "all-columns"]:
            if case == "repair":
                o.EDIT_A = [oldA[0], (5, 10, 9, 5)]
                o.EDIT_B = [oldB[0], (5, 8, 7, 5)]
            if case == "all-columns":
                o.EDIT_A = [
                    (47, 10, 7, 3),
                    (29, 10, 6, 0),
                    (47, 13, 7, 5),
                    (29, 13, 8, 0),
                ]
                o.EDIT_B = [oldB[0], (29, 8, 8, 6)]
            checks, steps = o.check()
            for (key, a), row in zip(o.sources(), checks, strict=True):
                b = a.copy()
                tr = home(b)
                before = bad(a)
                require(before == bad(b))
                expected = {}
                if case == "original":
                    if key in ["both", "A"]:
                        expected[28] = 4
                    if key in ["both", "B"]:
                        expected[50] = 2
                require(before == expected)
                require((column(b, 0) - column(a, 0)) % 10 == 1)
                if case == "all-columns" and key in ["measured", "both"]:
                    values = [column(a, x) for x in range(-55, 77)]
                    if key == "measured":
                        original = values
                    else:
                        require(values == original)
                if key == "both":
                    value = 3 if case == "all-columns" else 1
                    require(a[ix(47, 10)] == value and a[ix(47, 9)] == 7)
                    require(b[ix(47, 10)] == value and b[ix(47, 9)] == 7)
                    require(len(ring(b, MARK)) == 8)
                yield dict(
                    test=case,
                    **row,
                    bad_columns=str(before),
                    home_charge=column(a, 0),
                    upper=a[ix(47, 10)],
                    lower=a[ix(47, 9)],
                    north=a[ix(47, 8)],
                )
    finally:
        o.EDIT_A, o.EDIT_B = oldA, oldB


def verify():
    rows = list(variants())
    for r in rows:
        print(
            r["test"], r["case"], r["bad_columns"], r["start_radius"], r["end_radius"]
        )
    for k in (65, 66, 76):
        f = load(k, 19)
        defects = bad(f)
        require(defects)
        for _ in range(19):
            home(f)
            require(bad(f) == defects)
        print("Lifted template", k, defects)
    return rows


if __name__ == "__main__":
    verify()
