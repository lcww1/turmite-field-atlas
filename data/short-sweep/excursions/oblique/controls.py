#!/usr/bin/env python3
"""Optional diagnostic with an independent collection of positive examples."""
import csv
from math import gcd
from pathlib import Path
from sys import argv
from oblique import strip_cap

def check(data):
    counts = dict(diagonal=0, oblique=0, axial=0)
    with (data / 'highways.csv').open() as source:
        records = {r['rule']: r for r in csv.DictReader(source)}
    for path in sorted((data / 'traces').glob('*.csv')):
        w = path.stem
        row = records[w]
        dx, dy, P = [int(row[k]) for k in ('dx', 'dy', 'least_period')]
        if dx == 0 or dy == 0:
            counts['axial'] += 1
            continue
        g = gcd(dx, dy)
        A, B = sorted((abs(dx)//g, abs(dy)//g))
        with path.open() as trace:
            levels = [(dy*int(r['x']) - dx*int(r['y']))//g
                      for r in csv.DictReader(trace)]
        assert len(levels) == P, w
        W = max(levels) - min(levels)
        assert P <= g*strip_cap(w, A, B, W), (w, A, B, W)
        counts['diagonal' if A == B else 'oblique'] += 1
    print('Checked', counts['diagonal'], 'diagonal and', counts['oblique'],
          'oblique periods. Skipped', counts['axial'], 'axial periods.')

if __name__ == '__main__':
    check(Path(argv[1]) / 'data')
