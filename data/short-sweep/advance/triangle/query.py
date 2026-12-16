"""Project one or more literal blank LLRLRRLLL clocks to CSV.
Use extra.sh on a completed scratch build to certify additional examples.
"""

import sys, csv
from events import clock, generate

if __name__ == "__main__":
    if len(sys.argv) < 2:
        raise SystemExit("Give one or more decimal move counts, each at least 580451.")
    times = list(map(int, sys.argv[1:]))
    if min(times) < clock(4):
        raise SystemExit(
            "Earlier moves precede the proved box formula. Choose t >= 580451."
        )
    w = csv.writer(sys.stdout, lineterminator="\n")
    w.writerow(
        "move area x y heading west east south north block marker piece copy offset partial_area".split()
    )
    w.writerows(generate(None, times))
