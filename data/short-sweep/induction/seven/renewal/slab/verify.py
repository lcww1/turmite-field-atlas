"""Reproduce the fresh-entry and supply calculations one program at a time."""
import argparse
from pathlib import Path
import subprocess
import sys


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jobs", type=int, default=2, choices=range(1, 9),
                        help="workers for the last two fresh-entry levels")
    parser.add_argument("--full", action="store_true")
    args = parser.parse_args()
    root = Path(__file__).resolve().parent
    for name in ("entries20", "links"):
        command = [sys.executable, "-B", root/name/"verify.py"]
        if args.full:
            command.append("--full")
        if name == "entries20":
            command.extend(["--jobs", str(args.jobs)])
        subprocess.run(command, check=True)


if __name__ == "__main__":
    main()
