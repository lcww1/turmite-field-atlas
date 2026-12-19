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
    for folder in ("charges", "early", "limits", "strips", "stock", "short"):
        cmd = [sys.executable, "-B", HERE/folder/"verify.py"]
        if args.full:
            cmd.append("--full")
        if folder in ("limits", "stock", "short"):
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
    if 11*v["period_factor"] - 398 != 12*v["at_min_period_max"]:
        raise ValueError("check rate at minimum period")
    pair = v["stock16_short2_per_13_min"]
    minimum = base*horizon + 1
    first = 2*minimum - horizon*v["two_gap_stock16_min"]
    if 2*pair != minimum + 2*horizon or pair-first != v["stock16_at_floor_exact2_per_13_min"]:
        raise ValueError("check the two stock-16 rates")
    if v["peak6_read_offset_min"] + v["pair_max_lifetime"] != v["assumed_late_cap"]:
        raise ValueError("check the peak depth implication")


if __name__ == "__main__":
    main()
