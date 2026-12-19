#!/usr/bin/env python3
"""Reconstruct finite seeds for maximum quiet windows and optionally rerun search."""
from collections import defaultdict
from pathlib import Path
import csv
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent


def near(p, q, r):
    return max(abs((p-q).real), abs((p-q).imag)) <= r


def check(r, letters):
    path = []
    sites = defaultdict(list)
    p, d = 0j, 1j
    for j, turn in enumerate(letters):
        sites[p].append(j)
        path.append(p)
        d *= 1j if turn == 'L' else -1j
        p += d

    # Test each of the three initial phases separately against the full path.
    seed = {}
    for q, times in sites.items():
        for initial in range(3):
            last = 0
            for rank, j in enumerate(times):
                c = (initial + rank) % 3
                if 'LRL'[c] != letters[j]:
                    break
                if c and any(not near(v, q, r) for v in path[last:j]):
                    break
                last = j
            else:
                if initial:
                    seed[q] = initial
                break
        else:
            raise AssertionError((q, times))

    board = dict(seed)
    p, d = 0j, 1j
    for q, turn in zip(path, letters):
        c = board.get(p, 0)
        assert p == q and 'LRL'[c] == turn
        board[p] = (c + 1) % 3
        d *= 1j if turn == 'L' else -1j
        p += d
    return seed


def main():
    rows = list(csv.reader((HERE / 'quiet.csv').read_text().splitlines()))
    for r, branches, leaves, length, letters in rows:
        assert int(branches)+1 == int(leaves) and len(letters) == int(length)
        seed = check(int(r), letters)
        print(f'r={r}  length={length}  initial ink={len(seed)}')
        if '--seeds' in sys.argv:
            print(sorted((int(p.real), int(p.imag), c) for p, c in seed.items()))
    if '--small' not in sys.argv and '--full' not in sys.argv:
        return
    with tempfile.TemporaryDirectory() as temp:
        program = str(Path(temp) / 'quiet')
        subprocess.run(['c++', '-O3', '-std=c++17', str(HERE / 'quiet.cpp'),
                        '-o', program], check=True)
        other = str(Path(temp) / 'axisquiet')
        subprocess.run(['c++', '-O3', '-std=c++17', str(HERE / 'axisquiet.cpp'),
                        '-o', other], check=True)
        for r, branches, leaves, length, letters in rows:
            if int(r) > 3 and '--full' not in sys.argv:
                continue
            result = subprocess.run([program, r], check=True, capture_output=True,
                                    text=True)
            assert result.stderr.strip().split(',') == [r, branches, leaves, length]
            assert result.stdout.splitlines()[-1].split()[-1] == letters
            check2 = subprocess.run([other, r], check=True, capture_output=True,
                                    text=True)
            assert check2.stdout.strip().split(',') == [r, branches, leaves, length, letters]
            print('Both searches reproduced at radius', r, flush=True)


if __name__ == '__main__':
    main()
