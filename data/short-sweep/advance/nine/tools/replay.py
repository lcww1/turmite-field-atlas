"""Recheck each overlaid Lean module after a full source build."""

import subprocess as sp
import sys
import zipfile
from pathlib import Path

base = Path(__file__).resolve().parents[1]
if sys.argv[1] == "prior":
    with zipfile.ZipFile(base / "prior.zip") as z:
        todo = z.namelist()
    todo += [
        "TurmiteLean/Highways/SingleRight/" + n + ".lean"
        for n in ["FiniteProgress", "ReuseProgress"]
    ]
elif sys.argv[1] == "new":
    todo = [str(f.relative_to(base / "lean")) for f in (base / "lean").rglob("*.lean")]
else:
    raise ValueError("choose prior or new")
for name in sorted(todo):
    key = ".".join(Path(name).with_suffix("").parts)
    sp.run(["leanchecker", "--verbose", key], check=True)
print("Replayed", len(todo), "modules.")
