"""Undo each possible short predecessor and check it again in physical time."""
from itertools import product
from collections import Counter


def verify():
    cases = Counter()
    # Triple on x = -1, indexed from row -1 to row 1.
    for a, b, c in product(range(3), repeat=3):
        if (a == 0) == (b == 0):
            continue
        for u, v in product((0, 1), repeat=2):
            initial = {
                (-1, -1): a, (-1, 0): b, (-1, 1): c,
                (0, -1): 2, (0, 0): 1, (0, 1): 1,
                (1, -1): u, (1, 0): v,
            }
            # d labels the FORWARD incoming direction at the current cell.
            # Directions are north, east, south, west in that order.
            dirs = ((0, 1), (1, 0), (0, -1), (-1, 0))
            tape = initial.copy()
            x, y, d = 0, 0, 1
            history = []
            for _ in range(19):
                dx, dy = dirs[d]
                if x-dx == -2:
                    break
                x, y = x-dx, y-dy
                old = (tape[x, y] - 1) % 3
                tape[x, y] = old
                d = (d + (3 if old == 1 else 1)) % 4
                history.append((x, y, d))
            else:
                raise ValueError("no earlier crossing")
            if x != -1 or d != 1 or len(history) not in (2, 6, 10, 14, 18):
                raise ValueError("wrong entrance or time")
            cases[len(history)] += 1
            for pose in reversed(history):
                if (x, y, d) != pose:
                    raise ValueError("wrong physical pose")
                old = tape[x, y]
                tape[x, y] = (old + 1) % 3
                d = (d + (1 if old == 1 else 3)) % 4
                dx, dy = dirs[d]
                x, y = x+dx, y+dy
            if (x, y, d) != (0, 0, 1) or tape != initial:
                raise ValueError("failed forward replay")
    if cases != {2: 24, 6: 12, 10: 4, 14: 4, 18: 4}:
        raise ValueError(cases)
    print("All 48 predecessor cases verified in both directions")


if __name__ == "__main__":
    verify()
