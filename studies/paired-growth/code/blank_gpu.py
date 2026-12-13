"""Compare two implementations from blank for every rule. Run from the study root."""

import csv
import json
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np


def check(words, side, count, runner, root):
    states = []
    for w in words:
        bits = sum((c == "R") << i for i, c in enumerate(w))
        states.append(
            struct.pack(
                "<18I",
                len(w),
                bits,
                side,
                side // 2,
                side // 2,
                0,
                0,
                0,
                0,
                0,
                0,
                0,
                0,
                1,
                0,
                0,
                0,
                0,
            )
        )
    b = bytearray(side * side)
    b[side // 2 * side + side // 2] = 128
    with (root / "in").open("wb") as f:
        f.write(struct.pack("<III", len(words), side, 1))
        f.write(b"".join(states))
        for w in words:
            f.write(b)
        f.write(bytes(8 * len(words)))
    for mode in ("cpu", "metal"):
        run = subprocess.check_output(
            [runner, mode, str(root / "in"), str(root / mode), str(count), "16384"], text=True
        )
        if mode == "metal" and json.loads(run)["gpu"] <= 0:
            raise ValueError("GPU did not run")
    out = (root / "metal").read_bytes()
    if out != (root / "cpu").read_bytes():
        raise ValueError("endpoint disagreement")
    for j, w in enumerate(words):
        s = struct.unpack_from("<18I", out, 12 + j * 72)
        if s[11]:
            if side >= 4096:
                raise ValueError("guard")
            yield from check([w], 2 * side, count, runner, root)
            continue
        grid = np.frombuffer(
            out, offset=12 + len(words) * 72 + j * side * side, count=side * side, dtype=np.uint8
        ).reshape(side, side)
        ys, xs = np.where(grid & 128)
        assert s[6] == count and len(xs) == 1 + s[9]
        yield [
            w,
            count,
            int(xs.max() - xs.min() + 1),
            int(ys.max() - ys.min() + 1),
            s[3] - side // 2,
            s[4] - side // 2,
            s[5],
            len(xs),
            side,
        ]


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run with checks enabled")
    with open("data/roster.csv") as roster:
        words = [q["atlas"] for q in csv.DictReader(roster)]
    with (
        tempfile.TemporaryDirectory(dir=sys.argv[2]) as folder,
        open("data/blank-gpu.csv", "w", newline="") as dest,
    ):
        f = csv.writer(dest, lineterminator="\n")
        f.writerow(
            [
                "atlas",
                "clock",
                "width",
                "height",
                "east",
                "north",
                "heading",
                "visited",
                "allocated_side",
            ]
        )
        for start in range(0, len(words), 64):
            f.writerows(check(words[start : start + 64], 512, 1048576, sys.argv[1], Path(folder)))
