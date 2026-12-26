"""Post-run pruning by forced immediate predecessors, with the original calls unchanged."""
from sites30 import *
from ast import literal_eval


def predecessors(ports):
    # keys are board indices. A port has (heading, digit, visits required).
    incoming = {}
    for i, (h, digit, cost) in ports.items():
        need(price(digit) == cost)
        b = (h + (-1 if 1 <= digit <= 4 else 1)) % 4
        x, y = i % 132 - 55, i // 132 - 76
        dx, dy = D[b]
        x += dx
        y += dy
        if not (-55 <= x <= 76 and -76 <= y <= 75):
            continue
        j = ix(x, y)
        if j in ports and ports[j][0] == b and (x, y) != (0, 0):
            need(j not in incoming)
            incoming[j] = i
    return incoming


def analyse(ports):
    before = predecessors(ports)
    ruled = {}
    for j, i in before.items():
        r = i
        depth = 1
        while True:
            if ports[r][2] <= ports[j][2]:
                ruled[j] = (r, depth)
                break
            if r not in before:
                break
            r = before[r]
            depth += 1
            need(depth <= len(ports))
    return before, ruled


