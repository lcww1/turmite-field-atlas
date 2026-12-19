"""Direct replay of a prepared LRL prefix. Coordinates increase east and north."""
import argparse
import csv
from pathlib import Path
import sys


HERE = Path(__file__).resolve().parent
DELTA = ((0, 1), (1, 0), (0, -1), (-1, 0))  # N, E, S, W
SECOND = 66
STOP = 662


def require(ok, problem):
    if not ok:
        raise ValueError(problem)


def run():
    with (HERE / "paint.csv").open() as stream:
        reader = csv.reader(stream)
        require(next(reader) == ["x", "y", "colour"], "unexpected header")
        rows = [tuple(map(int, r)) for r in reader]
    board = {(x, y): c for x, y, c in rows}
    require(len(rows) == len(board) == 24, "wrong seed size")
    require(all(0 <= x <= 6 and -1 <= y <= 7 and c in (1, 2)
                for x, y, c in rows), "colour or coordinate out of range")
    for x in range(7):
        for y in range(-2, 8):
            if (x + y) % 2 == 0:
                require(sum((i, j) in board for i in (x, x+1) for j in (y, y+1)) % 2 == 0,
                        f"inconsistent parity at {x}, {y}")
    x, y, heading = -1, 0, 2
    path, last = [], {}
    for step in range(STOP + 2):
        site = (x, y)
        colour = board.get(site, 0)
        prior = last.get(site)
        path.append((step, x, y, heading, colour))
        # Check the interval from the preceding departure if present.
        # On a first contact check only the known path from the start.
        if colour:
            radius = max(max(abs(x-i), abs(y-j)) for _, i, j, _, _ in path[prior or 0:])
            if step < STOP+1:
                require(radius <= 7, f"early violation on physical step {step}")
            else:
                require((site, prior, colour, radius) == ((9, 5), 131, 1, 10),
                        "unexpected first wide nonzero read")
        if step == STOP+1:
            require(colour != 0, "missing final read")
            break
        last[site] = step
        board[site] = (colour + 1) % 3
        heading = (heading + (1 if colour == 1 else -1)) % 4
        dx, dy = DELTA[heading]
        x, y = x+dx, y+dy

    require(path[1][1:4] == (0, 0, 1) and path[SECOND+1][1:4] == (1, 5, 1),
            "entry alignment")
    require(min(r[1] for r in path[1:]) == 0 and min(r[1] for r in path[SECOND+1:]) == 1,
            "left the proposed half-plane")
    require(max(r[1] for r in path[1:SECOND+1]) == 7, "gap height")
    require(max(r[1] for r in path) == 17, "depth")
    return path


def stock(path, start):
    reads = {}
    for step, x, y, heading, colour in path[start+1:STOP+1]:
        reads.setdefault((x, y), (step-1, colour))
    return {p: v for p, v in reads.items() if v[1]}


def summary(path):
    first = stock(path, 0)
    second = stock(path, SECOND)
    written = {(x, y): step-1 for step, x, y, _, _ in path[1:SECOND+1]}
    used = set(first) & set(written)
    supplied = set(second) & set(written)
    require(len(first) == len(second) == 16 and len(used) == len(supplied) == 8,
            "stock and payment sizes")
    require(set(first)-used == set(second)-supplied, "incorrect surviving sites")
    for j, active in enumerate((first, second)):
        require(len({x for x, y in active}) == 7, "incorrect column count")
        require(len({y for x, y in active}) == (7, 5)[j], "incorrect row count")
    yield ("x", "y", "first_read", "first_colour", "used", "last_write_in_gap",
           "next_read", "next_colour", "supplied")
    for x, y in sorted(set(first) | set(second)):
        p = x, y
        yield (x, y, *first.get(p, ("", "")), int(p in used), written.get(p, ""),
               *second.get(p, ("", "")), int(p in supplied))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--trace", action="store_true", help="emit physical pre-read states instead")
    args = parser.parse_args()
    path = run()
    rows = list(summary(path))
    out = csv.writer(sys.stdout, lineterminator="\n")
    if args.trace:
        out.writerow(("step", "x", "y", "heading", "colour"))
        out.writerows(path)
    else:
        out.writerows(rows)
