#!/usr/bin/env python3
"""Check recorded drifting cycles without rotating any stored board."""
import csv
from pathlib import Path
from subprocess import run
from tempfile import TemporaryDirectory
import sys


HERE = Path(__file__).resolve().parent


def decode(w, r, key):
    q, i = divmod(key, r + 1)
    grid = {}
    for y in range(r):
        for x in range(r + 1):
            q, c = divmod(q, len(w))
            if c:
                grid[complex(x, y)] = c
    assert not q
    return complex(i, r), grid


def replay(row):
    w, rr, key, length, period, dx, dy, verdict = row
    r, key, length, period = map(int, (rr, key, length, period))
    drift = complex(int(dx), int(dy))
    assert drift and verdict in ('B', 'H')
    start, grid = decode(w, r, key)
    p, d, count = start, 1j, 0
    trajectory, drops = [], []
    # A cell can remain in the moving square precisely while every position
    # since it was written lies within r of it.
    real_box_origin = 0j
    for t in range(period):
        trajectory.append(p)
        a = grid.pop(p, 0)
        if a + 1 != len(w):
            grid[p] = a + 1
        d *= 1j if w[a] == 'L' else -1j
        p += d
        delta = p - real_box_origin
        if not (0 <= delta.real <= r and 0 <= delta.imag <= r):
            count += 1
            real_box_origin += d
        for q in list(grid):
            if max(abs((p-q).real), abs((p-q).imag)) > r:
                drops.append((t + 1, q))
                del grid[q]
    assert count == length and p == start + drift and d == 1j
    assert real_box_origin == drift
    assert grid == {q + drift: a for q, a in decode(w, r, key)[1].items()}
    collisions = []
    # Test all k >= 0 with p_j + k D = q by dot product and exact equality.
    norm = int(drift.real**2 + drift.imag**2)
    for t, q in drops:
        for j, z in enumerate(trajectory):
            u = q - z
            k, rem = divmod(int(u.real * drift.real + u.imag * drift.imag), norm)
            if not rem and k >= 0 and j + k * period >= t and z + k * drift == q:
                collisions.append((j + k * period, t, int(q.real), int(q.imag)))
    assert bool(collisions) == (verdict == 'B')
    if collisions:
        hit, lost, x, y = min(collisions)
        return f'{w} r={r} state {key} discards ({x},{y}) at {lost}, queries it at {hit}.'
    return f'{w} r={r} state {key} translates by ({dx},{dy}) every {period} moves.'


def main():
    rows = [s.split() for s in (HERE / 'drift.txt').read_text().splitlines()]
    for row in rows:
        print(replay(row))
    if '--full' not in sys.argv and '--small' not in sys.argv:
        return
    with TemporaryDirectory() as temp:
        program = str(Path(temp) / 'orbit')
        run(['c++', '-std=c++17', '-O3', str(HERE / 'orbit.cpp'), '-o', program],
            check=True)
        for record in csv.reader((HERE / 'cycles.csv').read_text().splitlines()):
            w, r = record[:2]
            if '--full' not in sys.argv and int(r) > 3:
                continue
            result = run([program, w, r, 'drifts'], check=True,
                         capture_output=True, text=True)
            assert result.stdout.strip() == ','.join(record)
            assert [s.split() for s in result.stderr.splitlines()] == [
                row for row in rows if row[:2] == [w, r]]
            print('Graph reproduced for', w, r, flush=True)


if __name__ == '__main__':
    main()
