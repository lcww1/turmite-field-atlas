#!/usr/bin/env python3
"""Check the support covers, receipts and, optionally, both complete searches."""
import argparse
import csv
import sys
from hashlib import sha256
from concurrent.futures import ThreadPoolExecutor
from itertools import combinations
from pathlib import Path
import subprocess
import tempfile


HERE = Path(__file__).resolve().parent


def masks():
    for subset in combinations(range(7), 4):
        if 0 in subset:
            yield 'col', sum(1 << x for x in subset), 9
    for subset in combinations(range(-7, 8), 4):
        if (0 in subset or 1 in subset) and max(subset + (0,)) - min(subset + (0,)) <= 7:
            yield 'row', sum(1 << (y+7) for y in subset), 0


def check_cover(cases):
    # Check that each smaller feasible projection also fits a tested superset.
    for size in range(1, 5):
        for subset in combinations(range(7), size):
            if 0 in subset:
                bits = sum(1 << x for x in subset)
                assert any(axis == 'col' and bits & m == bits for axis, m, _ in cases)
        for subset in combinations(range(-7, 8), size):
            if (0 in subset or 1 in subset) and max(subset + (0,)) - min(subset + (0,)) <= 7:
                bits = sum(1 << (y+7) for y in subset)
                assert any(axis == 'row' and bits & m == bits for axis, m, _ in cases)


def aggregate(rows):
    return tuple((sum if j < 5 else max)(col) for j, col in enumerate(zip(*rows)))


def parse(line):
    return tuple(map(int, line.split(',')))


def check_run(exe, key, expected):
    axis, mask, split = key
    if axis == 'quota':
        data = subprocess.check_output([exe, '7', str(mask)], text=True)
        assert parse(data.strip()) == (7, mask, 0) + expected
        return
    columns = mask if axis == 'col' else 127
    rows = mask if axis == 'row' else 32767
    data = subprocess.check_output([exe, '7', '1', str(split), '0', str(1 << split),
                                    str(columns), str(rows)], text=True)
    result = [parse(line) for line in data.splitlines()]
    assert len(result) == 1 << split
    assert all(row[:3] == (7, split, j) for j, row in enumerate(result))
    assert aggregate([row[3:] for row in result]) == expected, (exe, key)


def rebuild(name, args, cases, temp):
    exe = str(Path(temp) / name)
    subprocess.run(['c++', '-O3', '-std=c++17', '-pthread', str(HERE / (name + '.cpp')),
                    '-o', exe], check=True)
    runs = 0
    for key, expected in cases.items():
        if args.full or expected[0] <= 10000000:
            check_run(exe, key, expected)
            runs += 1
    for quota in (3, 5, 7):
        answer = parse(subprocess.check_output([exe, '7', str(quota)], text=True).strip())
        assert answer[4] + 1 == sum(answer[5:8])
        assert answer[-2] < 18 and answer[-1] <= 777
    print(f'{name} matched {runs} archived cases', flush=True)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--full', action='store_true')
    parser.add_argument('--parallel', action='store_true', help='use two CPU workers')
    args = parser.parse_args()
    with (HERE / 'masks.csv').open() as f:
        reader = csv.reader(f)
        next(reader)
        cases = {(a, int(m), int(s)): tuple(map(int, rest)) for a, m, s, *rest in reader}
    assert len(cases) == 240 and set(cases) == set(masks())
    check_cover(cases)
    for axis in ('col', 'row'):
        summary = aggregate([v for k, v in cases.items() if k[0] == axis])
        print(axis, summary, flush=True)
        assert summary[-2:] == (19, 931 if axis == 'col' else 958)
    for line in (HERE / 'quota.csv').read_text().splitlines():
        r, budget, zero, *stats = parse(line)
        assert r == 7 and zero == 0
        cases['quota', budget, 0] = tuple(stats)
    assert cases['quota', 11, 0][-2:] == (17, 777)
    for stats in cases.values():
        assert len(stats) == 7 and min(stats) >= 0 and stats[1] + 1 == sum(stats[2:5])
    with tempfile.TemporaryDirectory() as temp:
        with ThreadPoolExecutor(max_workers=2 if args.parallel else 1) as pool:
            jobs = [pool.submit(rebuild, name, args, cases, temp) for name in ('columns', 'epochs')]
            for job in jobs:
                job.result()


    for line in (HERE/"SHA256SUMS").read_text().splitlines():
        digest, name = line.split()
        if sha256((HERE/name).read_bytes()).hexdigest()!=digest:
            raise ValueError(f"changed receipt or checker {name}")
    with (HERE/"requirements.csv").open() as stream:
        next(stream)
        data, = csv.reader(stream)
    assert data == "LRL,7,16,6,5,832,10,11,20,82,881,300,13,7,366,8,27,23,5,6,14,42,29,16,9,9,12,12,13,5,2,1,59,31,24".split(",")
    for case in ("quota14","columns","moments","clock","entries",
                 "renewal","renewal/pressure","renewal/slab","renewal/upper"):
        flags = ["--full"] if args.full else []
        if args.parallel and case in ("quota14","columns","moments","renewal","renewal/slab","renewal/upper"):
            flags += ["--jobs","2"]
        subprocess.run([sys.executable,"-B","verify.py",*flags],cwd=HERE/case,check=True)
    for name in ("prefix.py","check.py"):
        subprocess.run([sys.executable,"-B",name],cwd=HERE/"columns/collar",check=True)
    witness = HERE/"columns/witness"
    assert subprocess.check_output([sys.executable,"-B","replay.py"],cwd=witness)==(witness/"results.csv").read_bytes()


if __name__ == '__main__':
    main()
