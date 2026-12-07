"""Verify the published southern-edge excerpts with Python's standard library."""
import csv
from pathlib import Path

DATA = Path(__file__).resolve().parents[1] / "data" / "westward-weave"
RULE = "LRLLRRLLLLLLRL"
HEADINGS = "NESW"
DELTAS = ((0, 1), (1, 0), (0, -1), (-1, 0))


def read(name):
    with (DATA / name).open(newline="") as stream:
        return list(csv.DictReader(stream))


def xy(row):
    return int(row["x"]), int(row["y"])


def check_window(path, start, end):
    assert [int(r["physical_move"]) for r in path] == list(range(start, end + 1))
    symbols = {}
    visited = set()
    for row, arrival in zip(path, path[1:]):
        point = xy(row)
        read_symbol = int(row["read"])
        if row["first_arrival"] == "1":
            assert point not in visited and read_symbol == 0
        visited.add(point)
        if point in symbols:
            assert symbols[point] == read_symbol
        assert row["turn"] == RULE[read_symbol]
        symbols[point] = (read_symbol + 1) % len(RULE)
        assert int(row["write"]) == symbols[point]
        incoming = HEADINGS.index(row["incoming"])
        outgoing = (incoming + (1 if row["turn"] == "R" else -1)) % 4
        assert HEADINGS[outgoing] == row["outgoing"] == arrival["incoming"]
        dx, dy = DELTAS[outgoing]
        assert xy(arrival) == (point[0] + dx, point[1] + dy)
    assert all(path[-1][key] == "" for key in ("read", "turn", "write", "outgoing"))


def main():
    poses = read("poses.csv")
    a = [r for r in poses if r["group"] == "78"]
    b = [r for r in poses if r["group"] == "83"]
    check_window(a, 216331296236962, 216331296238556)
    check_window(b, 257631810394913, 257631810395409)
    cells = {(x, y) for x in range(-346, -98) for y in (-502, -501)}
    assert set(map(xy, b[:-1])) == cells and len(b) - 1 == len(cells) == 496
    assert [int(r["read"]) for r in b[:-1]] == [5, 6, 6, 5] * 124
    first = {xy(r): int(r["physical_move"]) for r in a if r["first_arrival"] == "1"}
    assert sum(y == -501 for x, y in first) == 260
    assert sum(y == -502 and t >= 216331296238040 for (x, y), t in first.items()) == 259
    assert first[-91, -502] == 216331296237485
    pairs = read("shared-cells.csv")
    assert len(pairs) == 496
    for rank, (pair, pose) in enumerate(zip(pairs, b[:-1]), 1):
        point = xy(pair)
        assert point == xy(pose) and int(pair["westward_read_rank"]) == rank
        assert int(pair["group78_first_arrival"]) == first[point]
        assert pair["group83_departure"] == pose["physical_move"]
        assert pair["group83_read"] == pose["read"]
    print("Verified both eastward passes, 496 westward departures and every paired cell.")


if __name__ == "__main__":
    main()
