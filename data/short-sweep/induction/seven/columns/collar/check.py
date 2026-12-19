"""Enumerate short predecessor conditions for a nonzero first read at x = 5 or 6."""
from itertools import product
from pathlib import Path
import argparse
import csv
import sys

HERE = Path(__file__).resolve().parent


def panel(word):
    # Column zero first, in increasing order of row.
    return {(x, y): c for (x, y), c in zip(product((0, 1), (-1, 0, 1)), word)}


def balanced(a, k):
    # Lower left corners of complete right faces on three rows.
    for x in range(-k, 1):
        y = -(x % 2)
        count = sum(bool(a[x+i, y+j]) for i, j in product((0, 1), repeat=2))
        if count % 2 != int(x == -1):
            return False
    return True


def completions(word, k):
    for left in product(range(3), repeat=3*k):
        cells = dict(zip(product(range(-k, 2), (-1, 0, 1)), left + word))
        if balanced(cells, k):
            yield cells


def allowed(cells, k):
    # k = 0 follows the physical walk. Other cases undo departures.
    back = k != 0
    x, y, dx, dy = (-1, 0, -1, 0) if back else (0, 0, 1, 0)
    lo = hi = 0
    tape = cells.copy()
    for _ in range(512):
        lo, hi = min(lo, y), max(hi, y)
        if x < -k:
            return set()
        if (x, y) not in tape:
            return set(range(hi-7, lo+8))
        c = tape[x, y]
        tape[x, y] = (c + (-1 if back else 1)) % 3
        right = c != 2 if back else c == 1
        dx, dy = (dy, -dx) if right else (-dy, dx)
        x, y = x+dx, y+dy
    raise ArithmeticError("unterminated local walk")


def encode(possible):
    return sum(1 << (y+7) for y in possible)


def table():
    yield ["x0", "x1", "forward_rows", "rows_at_5", "rows_at_6"]
    counts = [0, 0, 0]
    for word in product(range(3), repeat=6):
        front = panel(word)
        if not balanced(front, 0):
            continue
        counts[0] += 1
        forward = allowed(front, 0)
        if not forward:
            continue
        counts[1] += 1
        surviving = []
        for k in (2, 1):
            possible = set()
            for tape in completions(word, k):
                possible |= forward & allowed(tape, k)
                if possible == forward:
                    break
            surviving.append(possible)
        if surviving[0] != forward:
            raise ValueError("unexpected reduction for column five")
        blocked = word[:3] == (2, 1, 1) and word[3] != 2 and word[4] != 2
        if blocked != (not surviving[1]):
            raise ValueError("unexpected blocked pattern")
        counts[2] += int(blocked)
        string = "".join(map(str, word))
        yield [string[:3], string[3:], str(encode(forward)), *map(str, map(encode, surviving))]
    if counts != [369, 135, 6]:
        raise ValueError(counts)


if __name__ == "__main__":
    cmd = argparse.ArgumentParser(description=__doc__)
    cmd.add_argument("--write", action="store_true", help="emit CSV on stdout")
    if cmd.parse_args().write:
        csv.writer(sys.stdout, lineterminator="\n").writerows(table())
    else:
        with (HERE / "patches.csv").open() as stream:
            if list(csv.reader(stream)) != list(table()):
                raise ValueError("inconsistent patch table")
        print("369 balanced panels, 135 surviving forward panels, 6 excluding column six")
