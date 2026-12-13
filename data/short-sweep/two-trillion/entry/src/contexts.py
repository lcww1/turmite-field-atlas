from pathlib import Path
import subprocess, sys, csv, io
from concurrent.futures import ThreadPoolExecutor
from compare import rows, save


def one(q):
    name = q["number"]
    args = [str(Path(sys.argv[1]).resolve())] + [
        q[k] for k in ("word", "clock", "x", "y", "heading", "read")
    ]
    raw = subprocess.run(args, text=True, capture_output=True, check=True)
    return [dict(number=name, **r) for r in csv.DictReader(io.StringIO(raw.stdout))]


selected = [r for r in rows("edits.csv") if r["number"] in ("310716746", "221959861")]
assert len(selected) == 2
with ThreadPoolExecutor(2) as pool:
    blocks = [r for group in pool.map(one, selected) for r in group]
save("context-blocks.csv.gz", blocks)
print(len(blocks), "occupied blocks")
