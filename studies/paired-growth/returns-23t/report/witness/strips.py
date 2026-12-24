"""First six, intervening trips, next contact and a separate single-entry probe."""

import csv
from pairs import *


def check():
    for r in csv.DictReader((P / "height-three.csv").open()):
        f = field(int(r["first"]))
        for t in map(int, r["lengths"].split()):
            q = home(f)
            require(len(q) == t and crossing(q) == ((-1, 3, 0), (-2, 2, 2)))
        g = f.copy()
        x, y, h = 1, 3, 0
        digits = []
        while y >= 3:
            i = ix(x, y)
            c = g[i]
            digits.append(str(c))
            g[i] = (c + 1) % 10
            h = (h + (-1 if left(c) else 1)) % 4
            x += int(h == 1) - int(h == 3)
            y += int(h == 0) - int(h == 2)
            require(len(digits) < 40128)
        require(
            "".join(digits) == r["probe_digits"]
            and (x, y, h) == (int(r["exit_if_shifted"]), 2, 2)
        )
        for t in map(int, r["silent"].split()):
            tr = home(f)
            require(len(tr) == t and not projection(tr))
        tr = home(f)
        ins = [a for a, b, c, d in tr if (b, c) == (3, 0)]
        outs = [a for a, b, c, d in tr if (b, c) == (2, 2)]
        require(
            ins == list(map(int, r["next_inlets"].split()))
            and outs == list(map(int, r["next_landings"].split()))
        )
        print(
            "After",
            r["after"],
            "probe length",
            len(digits),
            "exit",
            x,
            "actual later passages",
            list(zip(ins, outs)),
        )


if __name__ == "__main__":
    check()
