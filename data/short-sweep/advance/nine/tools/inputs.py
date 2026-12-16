"""Regenerate the 85 boundary proposals with the pinned stock program."""

import csv
import hashlib
import subprocess as sp
from pathlib import Path

if not __debug__:
    raise SystemExit("Enable Python assertions")
dest = Path(".lake/finite-input/9")
dest.mkdir(exist_ok=True, parents=True)
base = Path(__file__).resolve().parents[1]
for p in dest.glob("*.txt"):
    if p.stem not in [str(i) for i in range(1, 86)]:
        raise ValueError("Unexpected existing proposal " + str(p))
# Generate to a fresh subdirectory. Never replace different data.
import tempfile

with tempfile.TemporaryDirectory(dir=dest) as folder:
    exe = Path(folder) / "propose"
    sp.run(
        [
            "c++",
            "-std=c++17",
            "-O3",
            "scripts/single_right_classification/finite.cpp",
            "-o",
            exe,
        ],
        check=True,
    )
    result = sp.check_output(
        [exe, folder, "9", "662", "1424", "83587328", "983040"], text=True
    ).strip()
    assert result == "756315030 -425 681 2 -709 685", result
    rows = list(csv.DictReader((base / "evidence/proposals.csv").open()))
    assert len(rows) == 85
    for i, row in enumerate(rows, 1):
        src = Path(folder) / f"{i}.txt"
        data = src.read_bytes()
        assert int(row["part"]) == i and int(row["rights"]) == i * 983040
        assert int(row["bytes"]) == len(data)
        assert hashlib.sha256(data).hexdigest() == row["sha256"]
        out = dest / src.name
        if out.exists():
            assert out.read_bytes() == data, out
        else:
            with out.open("xb") as stream:
                stream.write(data)
print("Verified all 85 inputs and terminal clock, pose and vertical limits.")
