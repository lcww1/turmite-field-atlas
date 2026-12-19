#!/usr/bin/env python3
"""Recompute the right-face checks and optionally compare full search receipts."""
import argparse
import csv
import os
import subprocess
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def load(name, expected):
    data = {}
    for line in (ROOT / name).read_text().splitlines():
        key, *row = map(int, line.split())
        if key in data or len(row) != 7 or min(row) < 0:
            raise ValueError(f'bad row {key} of {name}')
        data[key] = row
    if sorted(data) != sorted(expected):
        raise ValueError(f'wrong index set in {name}')
    return data


def compare(paths, sample):
    found = set()
    for path in paths:
        with path.open(newline='') as file:
            for line, row in enumerate(csv.reader(file), 1):
                if not row or (line == 1 and row[0].lower() in ('r', 'radius')):
                    continue
                r, split, i, *values = map(int, row)
                if (r, split) != (6, 15) or i not in sample:
                    continue
                if i in found or values != sample[i]:
                    raise ValueError(f'duplicate or conflicting primary row for job {i}')
                found.add(i)
    if set(sample) != found:
        raise ValueError(f'missing {len(set(sample) - found)} primary jobs')
    print(f'All {len(found)} sampled radius-six jobs match the primary data')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--full', action='store_true', help='also replay r=5 and sampled r=6')
    parser.add_argument('--jobs', type=int, default=1)
    parser.add_argument('--ubsan', action='store_true', help='build with undefined-behaviour checks')
    parser.add_argument('--against', type=Path, nargs='+', metavar='CSV')
    args = parser.parse_args()
    if args.jobs < 1:
        parser.error('--jobs must be positive')
    small = load('small.txt', range(1, 6))
    sample = load('sample.txt', [*range(0, 32768, 251), 32767])
    for r, row in small.items():
        if row[1]+1 != sum(row[2:5]):
            raise ValueError(f'inconsistent unsplit tree at r={r}')
    if args.against:
        compare(args.against, sample)
    work = [(r, 0, 0, [r, *row]) for r, row in small.items() if args.full or r < 5]
    if args.full:
        work.extend((6, 15, i, [i, *row]) for i, row in sample.items())
    work.sort(key=lambda task: -task[-1][1])
    with tempfile.TemporaryDirectory() as temp:
        exe = Path(temp) / 'regions'
        flags = ['-O3', '-std=c++17']
        if args.ubsan:
            flags += ['-fsanitize=undefined', '-fno-sanitize-recover=all']
        subprocess.run([os.environ.get('CXX', 'c++'), *flags,
                        ROOT / 'regions.cpp', '-o', exe], check=True)

        def replay(task):
            r, cut, i, answer = task
            out = subprocess.check_output([exe, str(r), str(cut), str(i)], text=True)
            if list(map(int, out.split())) != answer:
                raise ValueError(f'replay disagrees for r={r}, split={cut}, job={i}')

        with ThreadPoolExecutor(max_workers=args.jobs) as pool:
            list(pool.map(replay, work))
    print(f'Reproduced {len(work)} receipts, {sum(task[-1][1] for task in work):,} queries')


if __name__ == '__main__':
    main()
