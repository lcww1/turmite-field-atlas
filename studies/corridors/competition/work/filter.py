"""Collapse duplicate reports from later two-billion-move replay jobs."""

import sys

seen = set()
for line in sys.stdin:
    op, t, *_ = line.split()
    if op == "P":
        continue
    if (op, t) not in seen:
        print(line, end="")
        seen.add((op, t))
