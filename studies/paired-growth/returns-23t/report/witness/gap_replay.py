"""Recheck each observed one-gap schedule from the numbered start in gaps.csv."""

import csv
from pairs import *


def check():
    data = (P / "gaps.bin").read_bytes()
    rows = list(csv.DictReader((P / "gaps.csv").open()))
    require(len(data) == 20064 * len(rows))
    totals = Counter()
    short = []
    for i, r in enumerate(rows):
        f = bytearray(data[i * 20064 : (i + 1) * 20064])
        gap = int(r["gap_after"])
        lengths = list(map(int, r["lengths"].split()))
        require(
            1 <= gap <= 6
            and len(lengths) == 8
            and sum(lengths[:7]) + int(r["first"]) == int(r["next_home"])
        )
        for j, length in enumerate(lengths):
            tr = home(f)
            require(len(tr) == length)
            if j < 7:
                require(
                    crossing(tr, 2)
                    == ((None, None) if j == gap else ((0, 2, 0), (-1, 1, 2)))
                )
            else:
                a = [x for x, y, h, c in tr if (y, h) == (2, 0)]
                b = [x for x, y, h, c in tr if (y, h) == (1, 2)]
                require(
                    a == list(map(int, r["inlets"].split()))
                    and b == list(map(int, r["landings"].split()))
                )
                if a[0] == 2:
                    require(gap in (3, 6))
                    totals[gap, tuple(a), tuple(b)] += 1
                    k = next(i for i, p in enumerate(tr) if p[:3] == (2, 2, 0))
                    if 1 <= tr[k][3] <= 4:
                        require(
                            tr[k + 1] == (1, 2, 3, 4) and tr[k + 2][:3] == (1, 1, 2)
                        )
                        short.append(int(r["first"]))
                    else:
                        require(int(r["first"]) == 22645314958816)
    require(len(short) == 5 and totals == {(6, (2,), (1,)): 6})
    print("Observed single gaps", len(rows), "shifted inlets", dict(totals))


if __name__ == "__main__":
    check()
