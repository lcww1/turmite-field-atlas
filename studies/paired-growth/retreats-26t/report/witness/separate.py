"""Check when the low inlet detaches from the central circuit."""

from chain import *


def verify():
    t, u, k, f = next(r for r in frames() if r[0] == 25900535127116)
    z = (42, 1, 1)
    tr = home(f.copy())
    require(t + len(tr) == u)
    route = ring(f, z)
    require(CENTRE in route and len(route) == 108)
    events = []
    for j, (x, y, h, c) in enumerate(tr):
        f[ix(x, y)] = (c + 1) % 10
        if c in (0, 4):
            new = ring(f, z)
            if (CENTRE in route) != (CENTRE in new):
                events.append((t + j, (x, y, h), c, len(new)))
            route = new
    require(events == [(25900535127332, (40, 2, 2), 0, 8)])
    require(len(route) == 8 and CENTRE not in route and len(ring(f, CENTRE)) == 100)
    print("Detached", events, route)


if __name__ == "__main__":
    verify()
