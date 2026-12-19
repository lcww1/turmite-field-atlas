"""Replay ordinary LRL on two prepared seeds. The entry is clock zero."""
import csv
from pathlib import Path


def solve(mask, job, tape):
    odd = set()
    for x, y in tape:
        for a in (x-1, x):
            for b in (y-1, y):
                if a >= 0 and (a+b) % 2 == 0:
                    odd.symmetric_difference_update([(a, b)])
    if odd:
        raise ValueError("unbalanced interior right faces")
    n = len(tape)
    x, y, dx, dy = -1, 0, 0, -1
    path, prev, bits, pending, old = [], {}, [], set(), set()
    for t in range(-1, 4096):
        z = x, y
        c = tape.get(z, 0)
        if t >= 0 and x < 0:
            raise ValueError("early west exit")
        radius = max((max(abs(u-x), abs(v-y)) for u, v in path[prev.get(z, 0):]), default=0)
        allowed = x >= 0 and bool(mask & (1 << x))
        if c and (radius > 7 or (z not in prev and not allowed)):
            if len(bits) < 14 or sum(k << j for j, k in enumerate(bits[:14])) != job:
                raise ValueError("job mismatch")
            return (mask, job, n, t, max(x, max(u for u, _ in path)),
                    len(old), len({u for u, _ in old}), x, y, c, radius, prev[z]-1, next((i-1 for i, (u, v) in enumerate(path) if u == 19), -1))
        if t >= 0 and z not in prev and c:
            old.add(z)
        if radius <= 7 and (z in pending or (z not in prev and allowed)):
            bits.append(int(c != 1))
            if z not in prev and c != 1:
                pending.add(z)
            else:
                pending.discard(z)
        prev[z] = len(path)
        path.append(z)
        tape[z] = (c+1) % 3
        dx, dy = (dy, -dx) if c == 1 else (-dy, dx)
        x, y = x+dx, y+dy
    raise ValueError("replay guard")


def main():
    seeds = {}
    with Path(__file__).with_name("paint.csv").open() as stream:
        next(stream)
        for row in csv.reader(stream):
            m, j, x, y, c = map(int, row)
            tape = seeds.setdefault((m, j), {})
            if x < 0 or c not in (1, 2) or (x, y) in tape:
                raise ValueError("invalid seed")
            tape[x, y] = c
    if set(seeds) != {(55, 15802), (107, 6522)}:
        raise ValueError("unexpected seeds")
    print("mask,job,painted,alarm_clock,max_x,reused,columns,x,y,colour,radius,prior,first_x19")
    for (m, j), tape in sorted(seeds.items()):
        print(*solve(m, j, tape), sep=",")


if __name__ == "__main__":
    main()
