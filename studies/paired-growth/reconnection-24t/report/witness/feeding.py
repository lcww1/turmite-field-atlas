"""Physical first-return stepper for the measured home boards."""
from pathlib import Path
from collections import Counter
import json

P = Path(__file__).resolve().parent
HOME = (0, 0, 0)
FIRST = 20019360112472
BASE = 20061615112752


def require(ok, *message):
    if not ok:
        raise ValueError(message)


def ix(x, y):
    require(-55 <= x <= 76 and -76 <= y <= 75, "bounds", x, y)
    return 132 * (y + 76) + 55 + x


def home(f):
    p = HOME
    events = []
    while True:
        x, y, h = p
        i = ix(x, y)
        c = f[i]
        events.append((*p, c))
        f[i] = (c + 1) % 10
        h = (h + (-1 if 1 <= c <= 4 else 1)) % 4
        p = x + (h == 1) - (h == 3), y + (h == 0) - (h == 2), h
        if p == HOME:
            return events
        require(len(events) < 40128, "no return")
