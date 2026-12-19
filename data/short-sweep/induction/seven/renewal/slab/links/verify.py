"""Check the three prior-supply searches using independent C++17 implementations."""
import argparse
import csv
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
BUDGET = {"all": 26, "boundary": 22, "reads": 33}
CONTROL = {"all": 14, "boundary": 14, "reads": 19}
FIRST_HIGH = {"all": 13, "boundary": 9, "reads": 15}
HEADER = "mode,phase,cost,calls,exits,stops,over,sets,placements,clock,depth,offset"


def validate(rows, mode, n):
    expected = [(kind, k) for kind in ("s", "t") for k in range(n+1)]
    if [(row[0], int(row[1])) for row in rows] != expected:
        raise ValueError(f"missing or misplaced row for {mode}")
    for row in rows:
        values = list(map(int, row[1:]))
        k, calls, exits, stops, over, sets, placements, clock, depth, offset = values
        if min(values) < 0 or clock >= 4096 or depth >= 64 or offset >= 64:
            raise ValueError(f"invalid bound in {row}")
        if sets > placements or exits + stops + over > calls:
            raise ValueError(f"inconsistent counters in {row}")
        if row[0] == "s":
            if not calls or sets > exits or placements > 105*sets:
                raise ValueError(f"invalid store counts in {row}")
            continue
        source = rows[k]
        if over or calls != exits + stops or placements > calls:
            raise ValueError(f"incomplete terminal search in {row}")
        if sets > int(source[6]) or placements > 15*sets:
            raise ValueError(f"invalid high placements in {row}")
        if bool(calls) != (k >= FIRST_HIGH[mode]):
            raise ValueError(f"unexpected first high supplier in {row}")


def saved(name, limits):
    with (HERE/name).open() as stream:
        if stream.readline().rstrip() != HEADER:
            raise ValueError("wrong header")
        raw = list(csv.reader(stream))
    result = {mode: [r[1:] for r in raw if r[0] == mode] for mode in limits}
    if len(raw) != sum(map(len, result.values())):
        raise ValueError("unknown mode")
    for mode, n in limits.items():
        validate(result[mode], mode, n)
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true")
    args = parser.parse_args()
    full, small = saved("counts.csv", BUDGET), saved("controls.csv", CONTROL)
    for mode, n in CONTROL.items():
        if small[mode][:n+1] != full[mode][:n+1]:
            raise ValueError(f"lower levels differ for {mode}")
        for k in range(n+1):
            if small[mode][n+1+k][6:8] != full[mode][BUDGET[mode]+1+k][6:8]:
                raise ValueError(f"alignment counts differ for {mode}")
    limits = BUDGET if args.full else CONTROL
    with TemporaryDirectory() as tmp:
        for program in ("continue", "restart"):
            exe = Path(tmp)/program
            subprocess.run([os.getenv("CXX", "c++"), "-std=c++17", "-O3",
                            HERE/(program+".cpp"), "-o", exe], check=True)
            for mode, n in limits.items():
                output = subprocess.check_output([exe, str(n), mode], text=True)
                rows = list(csv.reader(output.splitlines()))
                validate(rows, mode, n)
                if rows != (full if args.full else small)[mode]:
                    raise ValueError(f"counter mismatch in {program} for {mode}")
                print(program, mode, "agrees through", n, flush=True)
    with (HERE/"bounds.csv").open() as stream:
        next(stream)
        saved_bounds = list(csv.reader(stream))
    bounds = []
    for mode, n in BUDGET.items():
        trial = full[mode][n+1:]
        clock = max(int(r[8]) for r in trial)
        depth = max(int(r[9]) for r in trial)
        totals = [sum(int(r[i]) for r in trial) for i in (2, 3, 4)]
        bounds.append(list(map(str, [mode, n, n+1, FIRST_HIGH[mode], *totals, clock, depth])))
        if clock > 993 or depth >= 18:
            raise ValueError(f"terminal deadline exceeded for {mode}")
        print(mode, "earlier charges >=", n+1, "terminal test clock/depth", clock, depth)
    if bounds != saved_bounds:
        raise ValueError("terminal summary differs")


if __name__ == "__main__":
    main()
