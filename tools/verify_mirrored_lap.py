"""Check the public route, event coordinates and ordinal reflection using Python 3."""
import csv
import hashlib
import json
from pathlib import Path


def verify(folder):
    meta = json.loads((folder / "lap.json").read_text())
    packed = (folder / "turns.bin").read_bytes()
    table = folder / "first-reads.csv"
    assert hashlib.sha256(packed).hexdigest() == meta["turnsSha256"]
    assert hashlib.sha256(table.read_bytes()).hexdigest() == meta["firstReadsCsvSha256"]
    with table.open(newline="") as file:
        reads = list(csv.DictReader(file))
    assert len(reads) == 192
    assert len({(r["x"], r["y"]) for r in reads}) == 192
    start = meta["start"]
    length = meta["end"] - start
    assert length == 5_058_492 and len(packed) == (length + 7) // 8
    assert packed[-1] >> (length % 8) == 0
    dx, dy = (0, 1, 0, -1), (1, 0, -1, 0)
    x = y = heading = seen = 0
    next_event = int(reads[0]["lap_offset"])
    for step in range(length):
        right = (packed[step // 8] >> (step % 8)) & 1
        if step == next_event:
            row, partner = reads[seen], reads[191 - seen]
            assert (x, y) == (int(row["x"]), int(row["y"]))
            assert (x, -1 - y) == (int(partner["x"]), int(partner["y"]))
            assert (y > 0) == (seen < 96)
            assert row["incoming_heading"] == "NESW"[heading]
            assert row["turn"] == "L" and right == 0
            assert row["read_symbol"] == "0" and row["prelap_membership"] == "exterior-unread"
            assert int(row["rank"]) == seen + 1 and int(row["partner_rank"]) == 192 - seen
            assert int(row["physical_read_step"]) == start + step
            seen += 1
            next_event = int(reads[seen]["lap_offset"]) if seen < len(reads) else length
        heading = (heading + (1 if right else -1)) % 4
        x += dx[heading]
        y += dy[heading]
    assert seen == 192 and (x, y, heading) == (0, 0, 0)
    assert int(reads[96]["lap_offset"]) - int(reads[95]["lap_offset"]) == 2_573_591
    print("Verified 5,058,492 moves, 192 read positions, 96 reflected pairs and the final pose.")


if __name__ == "__main__":
    verify(Path(__file__).resolve().parents[1] / "data" / "llrr-mirrored-lap")
