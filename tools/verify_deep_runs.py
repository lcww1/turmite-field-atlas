"""Check the field study against its distributed checkpoints and event ledgers."""
import csv
import gzip
import hashlib
import io
import json
import math
import struct
from bisect import bisect_right
from collections import defaultdict
from pathlib import Path
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data/deep-runs"


def check_run(prefix):
    with ZipFile(DATA / f"{prefix}-evidence.zip") as packet:
        assert packet.testzip() is None
        summary = json.loads(packet.read("summary.json"))
        ledger = gzip.decompress(packet.read("first-arrivals.csv.gz")).decode()
        arrivals = list(csv.DictReader(io.StringIO(ledger)))
        groups = list(csv.DictReader(io.StringIO(packet.read("bursts.csv").decode())))
        if prefix == "release":
            assert packet.read("bursts.csv") == (DATA / "release-bursts.csv").read_bytes()
            assert packet.read("extent-records.csv") == (DATA / "release-extents.csv").read_bytes()
        else:
            assert packet.read("forecast-comparison.csv") == (DATA / "growth-forecast.csv").read_bytes()

    path = DATA / f"{prefix}-checkpoint.gz"
    assert hashlib.sha256(path.read_bytes()).hexdigest() == summary["final_checkpoint_sha256"]
    with gzip.open(path, "rb") as state:
        header = struct.Struct("<8s16sQiiiI")
        magic, word, step, x, y, heading, tile_count = header.unpack(state.read(header.size))
        assert magic == b"ATLS0001" and word.rstrip(b"\0").decode() == summary["rule"]
        assert step == summary["end"] and [x, y, heading] == summary["end_pose"]
        tiles = {}
        for _ in range(tile_count):
            key = struct.unpack("<ii", state.read(8))
            values = state.read(4096)
            assert key not in tiles and len(values) == 4096
            tiles[key] = values
        assert state.read(1) == b""
    total = sum(len(tile) - tile.count(0) for tile in tiles.values())
    assert total == summary["end_track"] == summary["start_track"] + len(arrivals)
    sites = {(int(r["x"]), int(r["y"])) for r in arrivals}
    assert len(sites) == len(arrivals)
    assert all(tiles[x // 64, y // 64][(y % 64) * 64 + x % 64] for x, y in sites)
    clocks = [int(r["step"]) for r in arrivals]
    assert all(a < b for a, b in zip(clocks, clocks[1:]))
    starts = [0] + [i for i in range(1, len(clocks)) if clocks[i] - clocks[i-1] > 1_000_000]
    expected = [(clocks[i], clocks[j-1], j-i) for i, j in zip(starts, starts[1:] + [len(clocks)])]
    assert expected == [(int(g["first"]), int(g["last"]), int(g["new_cells"])) for g in groups]
    assert step - clocks[-1] == summary["quiet_to_endpoint"]
    return summary, clocks


def main():
    release, clocks = check_run("release")
    assert (clocks[0], release["end_track"], release["largest_burst"]["new_cells"]) == (
        439166004110, 498722, 118151)
    extents = defaultdict(list)
    with (DATA / "release-extents.csv").open() as f:
        for row in csv.DictReader(f):
            extents[int(row["burst"])].append(row)
    for number in (4, 17, 21):
        first = extents[number][:8]
        assert "".join(r["side"] for r in first) == "WNESWNES" and first[-1]["heading"] == "2"
    assert [len(extents[n]) for n in (4, 17, 21)] == [8, 8, 180]
    eighth, ninth = extents[21][7:9]
    assert ninth["side"] == "W" and int(ninth["step"]) - int(eighth["step"]) == 5387

    growth, clocks = check_run("growth")
    with ZipFile(DATA / "growth-evidence.zip") as packet:
        plan = json.loads(packet.read("forecast.json"))
    previous, anchor = plan["tracks"][-2:]
    gain, ratio = anchor - previous, anchor / previous
    with (DATA / "growth-forecast.csv").open() as f:
        rows = list(csv.DictReader(f))
    assert len(rows) == 101
    errors = [[], []]
    for i, row in enumerate(rows):
        t = int(row["step"])
        assert t == round(plan["steps"][-1] * 10 ** (i / 100))
        observed = anchor + bisect_right(clocks, t)
        assert observed == int(row["observed"])
        elapsed = math.log10(t / plan["steps"][-1])
        for j, (name, value) in enumerate([
            ("equal_gain", anchor + elapsed * gain), ("equal_ratio", anchor * ratio ** elapsed)
        ]):
            assert math.isclose(value, float(row[name]), rel_tol=1e-12)
            if i:
                errors[j].append(abs(observed - value))
    assert growth["end_track"] == 126618
    assert [round(sum(series) / len(series)) for series in errors] == [3946, 2588]
    assert [round(growth["end_track"] - float(rows[-1][name])) for name in ("equal_gain", "equal_ratio")] == [4722, 235]
    print("Verified both endpoint censuses, discovery bursts, three south-edge arrivals and 100 held-out forecasts.")


if __name__ == "__main__":
    main()
