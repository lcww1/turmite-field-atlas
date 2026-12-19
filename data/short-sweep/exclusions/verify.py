"""Compare the full constrained half-plane. Use --full to regenerate it three ways."""
import argparse
import gzip
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--full", action="store_true", help="compile and run all three C++17 replays")
args = parser.parse_args()
for line in (HERE / "SHA256SUMS").read_text().splitlines():
    sha, name = line.split()
    if hashlib.sha256((HERE / name).read_bytes()).hexdigest() != sha:
        raise ValueError(name)

from endpoints import verify
verify()

with tempfile.TemporaryDirectory() as tmp:
    work = Path(tmp)
    for name in ("q1-n1.txt", "q2-n107.txt"):
        shutil.copyfile(HERE / name, work / name)
    if args.full:
        for name in ("entrance", "independent", "audit"):
            binary = work / name
            subprocess.run([os.environ.get("CXX", "c++"), "-std=c++17", "-O3",
                            HERE / (name + ".cpp"), "-o", binary], check=True)
            output = subprocess.check_output([binary], cwd=work)
            print(output.decode(), end="", flush=True)
            receipt = "poses.txt" if name == "entrance" else name + ".txt"
            if output != (HERE / receipt).read_bytes():
                raise ValueError(receipt)
    for t in (12676237591, 12676478447):
        raw = gzip.decompress((HERE / f"{t}.txt.gz").read_bytes())
        path = work / f"{t}.txt"
        if args.full and path.read_bytes() != raw:
            raise ValueError(path.name)
        path.write_bytes(raw)
    result = subprocess.check_output([sys.executable, "-B", HERE / "check_entrance.py"], cwd=work)
    print(result.decode(), end="")
    if result != (HERE / "plane-check.txt").read_bytes():
        raise ValueError("unexpected comparison")
    # Extra paint one cell beyond the model window is fatal even with a perfect interior.
    with (work / "12676478447.txt").open("a") as plane:
        plane.write("1874 1057 1\n")
    test = subprocess.run([sys.executable, "-B", HERE / "check_entrance.py"],
                          cwd=work, capture_output=True)
    if not test.returncode or b"mismatch in/out 0/1" not in test.stdout:
        raise ValueError("exterior corruption escaped detection")
    print("Single-cell corruption rejected.")
