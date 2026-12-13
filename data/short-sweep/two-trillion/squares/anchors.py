import os, gzip
from pathlib import Path

r = Path(os.environ["D"]) / "trillion/square/audit/anchors.txt.gz"
p = Path("eight.txt")
times = (
    set(map(int, p.read_text().split()))
    | {int(t.split()[0]) for t in gzip.open(r, "rt")}
    | {15009734658}
)
p.write_text("".join(str(t) + "\n" for t in sorted(times)))
