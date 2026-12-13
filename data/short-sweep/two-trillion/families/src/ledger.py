"""The earlier denominator, pinned independently of later catalogue changes."""

from pathlib import Path
import csv, hashlib, io, os, subprocess

rev = "14705a7e0bfbdb16256585941dc7cf4a8cee1c82"
raw = subprocess.check_output(
    ["git", "-C", os.environ["H"], "show", rev + ":data/coverage/rules.csv"]
)
assert (
    hashlib.sha256(raw).hexdigest()
    == "7ebe6006ba7bdc53d025a63e2d31a9cfb1679aefa52a0d8108ac7bb8d16743dd"
)
rows = []
for q in csv.DictReader(io.StringIO(raw.decode())):
    w = q["rule"]
    if len(w) in (9, 10) and w not in (w * 2)[1:-1]:
        rows.append(dict(word=w, status=q["status"], exclusion=q["exclusion"]))
assert len(rows) == 747
with (Path(__file__).resolve().parent.parent / "data/ledger.csv").open("w") as f:
    wr = csv.DictWriter(f, fieldnames=rows[0].keys(), lineterminator="\n")
    wr.writeheader()
    wr.writerows(rows)
