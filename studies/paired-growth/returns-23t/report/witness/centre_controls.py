"""Two independent entry controls and an exhaustive comparison on fixed routes.
The altered starts satisfy necessary conditions only. They are not observations.
"""

from splice import boards, MARK, CENTRE, HOME, ix, home, route, P, require
from itertools import combinations
from balance import faults
import csv

T = 22409279148008
CHANGES = [(25, 5, -50), (41, 2, -42)]


def run():
    original = dict(boards("guard-clocks"))[T]
    final = original.copy()
    base = home(final)
    require(len(base) == 468 and base[162] == (43, 1, 2, 0))
    changes = [r[:3] for r in base[163:] if r[3] in (0, 4)]
    require(len(changes) == 55)
    # Direct full-board comparisons, separate from the graph and dynamic programme.
    successes = []
    for size in range(3):
        for subset in combinations(changes, size):
            board = final.copy()
            for x, y, h in subset:
                p = ix(x, y)
                board[p] = (board[p] - 1) % 10
            if CENTRE in route(board):
                successes.append(subset)
    require(successes == [((41, 2, 3), (25, 5, 0))])
    print("Direct final-route checks 1541. Unique minimum", successes)
    rows = []
    for bits in [0, 1, 2, 3]:
        f = original.copy()
        changed = set()
        padding = set()
        for i, (x, y, far) in enumerate(CHANGES):
            if bits & (1 << i):
                for v in (y, -1 - y):
                    require(f[ix(x, v)] == 3 and f[ix(far, v)] == (3 if i == 0 else 4))
                    f[ix(x, v)] = 1
                    f[ix(far, v)] -= 2
                    padding.add((far, v))
                    changed.add((x, v))
        require(not any(faults(f)))
        require(
            all(
                f[ix(x, y)] == f[ix(x, -1 - y)]
                for y in range(76)
                for x in range(-55, 77)
            )
        )
        original_route = route(f)
        first = home(f)
        require(original_route == [r[:3] for r in first] == [r[:3] for r in base])
        require({r[:2] for r, s in zip(first, base) if r != s} == changed)
        require(not any(faults(f)))
        alt = route(f)
        second = home(f)
        require(alt == [r[:3] for r in second])
        require(not any(faults(f)))
        require(not padding.intersection(r[:2] for r in first + second))
        at = [j for j, r in enumerate(second) if r[:3] == CENTRE]
        require(at == ([176] if bits == 3 else []))
        if at:
            require(second[at[0]][3] == 6)
        require(len(second) == [220, 500, 220, 532][bits])
        change = dict(
            edited25=bits & 1,
            edited41=bits >> 1,
            first_moves=len(first),
            same_poses=1,
            changed_reads=sum(r != s for r, s in zip(first, base)),
            second_moves=len(second),
            centre_offset=at[0] if at else "",
            centre_digit=second[at[0]][3] if at else "",
            faults=0,
        )
        rows.append(change)
        print(change)
    return rows


def second_case():
    t = 22731432764088
    original = dict(boards("guard-clocks"))[t]
    first = home(original.copy())
    require(first[138] == (41, 3, 2, 0) and first[139] == (40, 3, 3, 4))
    rows = []
    for change in (0, 1):
        d = original.copy()
        if change:
            for y in [3, -4]:
                require(d[ix(40, y)] == 3 and d[ix(-41, y)] == 7)
                d[ix(40, y)] = 1
                d[ix(-41, y)] = 5
        require(not any(faults(d)))
        a = home(d)
        require(len(a) == 300 and [r[:3] for r in a] == [r[:3] for r in first])
        require(not any(faults(d)))
        expected = route(d)
        b = home(d)
        require([r[:3] for r in b] == expected and len(b) == [644, 692][change])
        require(not any(faults(d)))
        require(all(r[:2] not in [(-41, 3), (-41, -4)] for r in a + b))
        if change:
            require(b[314][:3] == (41, 3, 2) and b[324] == (*CENTRE, 6))
        else:
            require(CENTRE not in expected)
        rows.append(
            dict(
                edited40=change,
                first=len(a),
                second=len(b),
                entry=314 if change else "",
                centre=324 if change else "",
                digit=6 if change else "",
            )
        )
    print(rows)
    return rows


if __name__ == "__main__":
    run()
    second_case()
