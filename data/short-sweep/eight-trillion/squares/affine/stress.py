"""Check header perturbations and fresh direct samples. Direct samples supplement the proof."""

import csv, json, subprocess, sys
from copy import deepcopy
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from check import clock, prove, reference_case
from replay import initial, replay
from certify import cyclic

if not __debug__:
    raise RuntimeError("keep assertions enabled")


def controls():
    d = json.loads(Path(__file__).with_name("schedule.json").read_text())
    ref = reference_case()
    for change in range(6):
        q = deepcopy(d)
        if change == 0:
            q["start"]["groups"][0][1][0][0] += 4
        if change == 1:
            q["step1"]["groups"][0][1][0][1] += 4
        if change == 2:
            q["step0"]["groups"][0][0][2] += 1
        if change == 3:
            q["end0"]["tail"][0] += 1
        if change == 4:
            q["anchor1"][0][4] += 1
        if change == 5:
            q["step1"]["groups"][-1][1][0][2] += 1
        try:
            prove(q, ref)
        except (AssertionError, ValueError):
            continue
        raise RuntimeError("unexpected acceptance", change)
    # A different integer representative of the SAME anchor colour must still pass.
    # In this chart, j=20+2u, k=j+v and n=123+12u+6v.
    q = deepcopy(d)
    for i, v in enumerate((123, 12, 6), 2):
        q["anchor0"][0][i] += v
    prove(q, ref)
    print(
        "Rejected six faulty schedules. Accepted an equivalent modulus shift on the even anchor."
    )


def north(k, h):
    assert k >= 3 and h >= 10
    p = h % 2
    t = clock(k) + {3: 256, 4: 88, 5: 76, 6: 36, 7: 24, 8: 24}.get(k, 0)
    return (
        t + 24 * h * h - 38 * h - 2020 - 12 * p,
        4 * h * h + 3 - 2 * p,
        4 - h - 2 * p,
        h,
        0,
        -h - 1,
        h,
        -h,
        h,
    )


def outside(board):
    return {z: c for z, c in board.items() if not (-7 <= z[0] <= 6 and -6 <= z[1] <= 6)}


def direct(build, target):
    controls()
    f = build / "sample"
    entries = []
    for h in (10, 67):
        original, rows = replay(cyclic(14, 3), h)
        for k in [
            3,
            8,
            9,
            10,
            17,
            19,
            20,
            21,
            22,
            25,
            31,
            37,
            41,
            47,
            51,
            65,
            78,
            91,
            133,
            251,
            401,
            509,
            999,
            1000,
            1001,
            2000,
        ]:
            n = 6 * k + 3
            data = subprocess.check_output(
                [build / "jump", str(n), "2", str(h), "100000000", f], text=True
            )
            result = tuple(map(int, data.strip().split(",")))
            assert result[:3] == (n, 2, 0) and result[3:12] == north(k, h)
            table = initial(Path(str(f) + ".start.csv"))
            assert sum(table.values()) == result[3]
            assert result[-1] == sum(
                2 * (v // n) + int(v % n >= 3) for v in table.values()
            )
            if h == 10 and k >= 9:
                assert result[-1] == 16 * k * k + 32 * k + 396
            assert set(table) == set(original) and outside(table) == outside(original)
            dual = n <= 255
            if dual:
                direct_summary = subprocess.check_output(
                    [build / "trace", cyclic(n, 3), str(h), "100000000", f, "save"],
                    text=True,
                )
                assert tuple(
                    map(int, direct_summary.splitlines()[-1].split(",")[:9])
                ) == north(k, h)
                assert table == initial(Path(str(f) + ".start.csv"))
            entries.append(
                (k, n, h, *result[3:12], result[-1], len(outside(table)), int(dual))
            )
    print(
        "Exact north states",
        len(entries),
        "including literal replays",
        sum(r[-1] for r in entries),
    )
    with target.open("w") as f:
        o = csv.writer(f, lineterminator="\n")
        o.writerow(
            "k n h t visited x y d west east south north rights outer_sites literal_match".split()
        )
        o.writerows(entries)


if __name__ == "__main__":
    direct(Path(sys.argv[1]), Path(sys.argv[2]))
