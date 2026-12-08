"""Reconcile the write history with the published westward weave."""
import csv
from pathlib import Path

DATA = Path(__file__).resolve().parents[1] / "data"


def read(name):
    with (DATA / name).open(newline="") as stream:
        return list(csv.DictReader(stream))


def main():
    writes = read("writing-the-weave/writes.csv")
    bursts = read("writing-the-weave/bursts.csv")
    weave = read("westward-weave/shared-cells.csv")
    field = {(x, y): 1 if y == -502 else 2 for x in range(-346, -98) for y in (-502, -501)}
    counts = dict.fromkeys(field, 0)
    clock = 216331296238555
    assert [int(s["group"]) for s in bursts] == list(range(78, 83))
    assert len(writes) == 1984
    for stage in bursts:
        subset = [w for w in writes if w["group"] == stage["group"]]
        assert len(subset) == int(stage["strip_writes_in_excerpt"])
        for row in subset:
            x, y, t = (int(row[k]) for k in ("x", "y", "departure"))
            assert int(stage["burst_start"]) <= t < int(stage["burst_end"]) and clock < t
            clock = t
            old = field[x, y]
            turn = "LRLLRRLLLLLLRL"[old]
            heading = "NESW".index(row["incoming"])
            assert row["outgoing"] == "NESW"[(heading + (1 if turn == "R" else -1)) % 4]
            assert int(row["read"]) == old and int(row["write"]) == (old + 1) % 14
            field[x, y] = int(row["write"])
            counts[x, y] += 1
        for (x, y), value in field.items():
            assert value == int(stage["end_lower" if y == -502 else "end_upper"])
    assert set(counts.values()) == {4}
    assert {(int(r["x"]), int(r["y"])): int(r["group83_read"]) for r in weave} == field
    assert int(weave[0]["group83_departure"]) - (clock + 1) == 18674549910237
    print("Verified 1,984 writes, five burst endpoints and all 496 subsequent reads.")


if __name__ == "__main__":
    main()
