"""Regenerate the small facts and compare all Lean source hashes.
Requires only Python. A full proof rebuild is a separate check.
"""

import csv, gzip, hashlib, json, sys
from pathlib import Path
import budget, propose, events
from seed import seed

if not __debug__:
    raise RuntimeError("Enable assertions")
base = Path(__file__).resolve().parent
out = Path(sys.argv[1])
out.mkdir()
propose.prefix(out)
propose.routes(out)
with (base / "queries.csv").open() as f:
    expected = list(csv.DictReader(f))
events.generate(out, [int(r["move"]) for r in expected])
budget.generate(out)
for name in ["events.csv", "queries.csv"]:
    assert (base / name).read_bytes() == (out / name).read_bytes()
sources = {}
for folder in (base, base / "family", out):
    for p in folder.glob("*.lean"):
        assert p.name not in sources
        sources[p.name] = p
hashes = (base / "checks/all.sha256").read_text().splitlines()
assert len(hashes) == len(sources)
for line in hashes:
    digest, name = line.split()
    raw = sources[name].read_bytes()
    assert hashlib.sha256(raw).hexdigest() == digest, name
    if (base / "generated" / name).exists():
        assert (base / "generated" / name).read_bytes() == raw, name
print(len(hashes), "Lean source files agree with the full kernel replay")
print(len(expected), "named queries and 18 intervals reproduced")

for shared in (False, True):
    folder = base / "examples" / ("shared" if shared else "")
    with (folder / "golly.csv").open() as f:
        golly = list(csv.DictReader(f))
    assert len(golly) == 14
    cells = None
    for w in ("LLRLRRL", "LLRLRRLL"):
        raw = gzip.decompress((folder / (w + ".json.gz")).read_bytes())
        data = json.loads(raw)
        assert seed(w, shared) == data
        if shared:
            assert len(data["cells"]) == 26188
            assert all(1 <= v <= 6 for _, _, v in data["cells"])
            if cells is not None:
                assert cells == data["cells"]
            cells = data["cells"]
        rows = [r for r in golly if r["palette"] == w]
        assert len(rows) == 7 and all(
            hashlib.sha256(raw).hexdigest() == r["sha256_unpacked_seed"] for r in rows
        )
        print(w, len(data["cells"]), "nonzero cells and all seed hashes verified")
