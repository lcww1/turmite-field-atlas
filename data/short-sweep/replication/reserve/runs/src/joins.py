import hashlib, os, csv, subprocess
from pathlib import Path

p = Path(os.environ["PREV"]) / "work/live"
with open("work/joins.tmp", "w") as output:
    for row in csv.DictReader(open("freeze/predictions.csv")):
        w = row["rule"]
        src = p / (w + ".zstblocks")
        with src.open("rb") as f:
            assert hashlib.file_digest(f, "sha256").hexdigest() == row["sha256"]
        v = subprocess.check_output(
            ["build/overlap", w, src, Path("freeze/anchors") / w], text=True
        )
        print(v.strip(), file=output, flush=True)
os.rename("work/joins.tmp", "runs/join.txt")
