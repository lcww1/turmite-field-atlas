#!/usr/bin/env python3
"""Exhaust a necessary local relaxation of first-frontier crossings.

Run with Python 3. No data files are needed. See SPEED.md for the argument.
"""

import csv
import sys

PHASES = ("LLLRR", "LLRRL", "LRRLL", "LLRRR", "LRRRL")
LIMIT = 40                       # only used for the finite low-cost case
WORD = "LLLRR"


def local(phase):
    """States of one right face with two inward ports before the first outward R.

    (u,v,b,h) counts all tests at A and B, tests at B by this face, and completed
    O1-O2 visits. Every arrival from the left is processed to the next exit.
    """
    ordinary = {(0, 0, 0, 0)}
    todo = list(ordinary)
    terminal = set()
    for u, v, b, h in todo:
        for entry in (0, 1):
            # The input is a test by the left face at A or B, including misses.
            n = [u, v, h, h]
            j = entry
            c = b
            cross = WORD[(n[j] + phase) % 5] == "R"
            n[j] += 1
            if cross:
                # Odd parity of activated ports forces an exit in one turn.
                for _ in range(4):
                    j = (j + 1) % 4
                    c += (j == 1)
                    cross = WORD[(n[j] + phase) % 5] == "R"
                    n[j] += 1
                    if cross:
                        break
                if not cross:
                    raise ValueError("unclosed angular cycle")
                if j >= 2:
                    if j != 2 or n[2] != h+1 or n[3] != h:
                        raise ValueError("unexpected terminal port")
                    if n[0] + n[1] <= LIMIT:
                        terminal.add((n[0], n[1], c, h))
                    continue
            if n[2] != n[3]:
                raise ValueError("unequal ordinary outward counts")
            state = n[0], n[1], c, n[2]
            if n[0] + n[1] <= LIMIT and state not in ordinary:
                ordinary.add(state)
                todo.append(state)
    return ordinary, terminal


def transfer(phase, states):
    """Row relation with two additive weights, local time and predecessor demand."""
    def crosses(n):
        return sum(WORD[(phase+i) % 5] == "R" for i in range(n))
    for u, v, b, h in states:
        x, y = v-b, u-b
        if min(x, y) < 0:
            continue
        demand = 2 * max(u-h, y) - crosses(u) - crosses(v)
        yield x, y, (u+v, demand)


def plus(a, b):
    return a[0]+b[0], a[1]+b[1]


def distances(edges, reverse=False):
    """Lexicographic minimum from or to the all-zero boundary."""
    d = {0:(0, 0)}
    for _ in range(LIMIT + 1):
        changed = False
        for a, b, weight in edges:
            if reverse:
                a, b = b, a
            if a in d and (b not in d or plus(d[a], weight) < d[b]):
                d[b] = plus(d[a], weight)
                changed = True
        if not changed:
            return d
    raise ValueError("negative cycle or invalid state bound")


def proof(phase):
    ordinary, terminal = local(phase)
    edges = list(transfer(phase, ordinary))
    left = distances(edges)
    right = distances(edges, reverse=True)
    cost, earlier = min(plus(plus(left[x], w), right[y])
                        for x, y, w in transfer(phase, terminal)
                        if x in left and y in right)
    if cost > LIMIT or cost % 2:
        raise ValueError("unexpected minimum")
    # The precursor transfer count must be odd. For phases 0 and 1, the
    # extra R in an odd pair costs respectively 4 and 3 tests.
    if phase < 2:
        odd = earlier if earlier % 2 else earlier + 1
        raw = 5 * (odd // 2) + 4 - phase
        even = raw + (raw % 2)
        speed = min(cost+2, (cost+even)//2) if even > cost else cost
    else:
        even, speed = "", cost
    return (PHASES[phase], phase, len(ordinary), len(terminal),
            cost, earlier, even, speed)


if __name__ == "__main__":
    out = csv.writer(sys.stdout, lineterminator="\n")
    out.writerow(("word", "phase", "ordinary", "terminal", "min_column",
                  "predecessor_transfers_if_min", "predecessor_tests_if_min",
                  "moves_per_unit"))
    for i in range(5):
        out.writerow(proof(i))
