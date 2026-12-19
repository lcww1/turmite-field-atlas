"""Replay the LRL upper-bound checks and independently check the arithmetic."""
import argparse
import csv
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true")
    parser.add_argument("--jobs", type=int, choices=range(1, 33), default=1)
    args = parser.parse_args()
    for folder in ("charges", "early", "limits", "strips", "stock"):
        cmd = [sys.executable, "-B", HERE/folder/"verify.py"]
        if args.full:
            cmd.append("--full")
        if folder in ("limits", "stock"):
            cmd.extend(["--jobs", str(args.jobs)])
        subprocess.run(cmd, check=True)
    subprocess.run([sys.executable, "-B", HERE/"strips/pairs.py"], check=True)
    # The lower bound is 7 + 1/13. Subtract at most six long links.
    with (HERE.parents[1]/"requirements.csv").open() as stream:
        row, = csv.DictReader(stream)
    v = {key:int(value) for key,value in row.items() if key != "rule"}
    base, horizon = v["renewals_per_column_floor"], v["excess_prefix"]
    short = 1 + (base - v["long_per_column_max"]) * horizon
    window = 2 + (36 + base - v["last_entry_sites"] + 1) * horizon
    if short != v["short_per_13_min"] or window != v["renewal_window"] or horizon != 13:
        raise ValueError("check lifetime or varying-stock calculation")
    if 11*v["period_factor"] - 374 != 12*v["at_min_period_max"]:
        raise ValueError("check rate at minimum period")


if __name__ == "__main__":
    main()
