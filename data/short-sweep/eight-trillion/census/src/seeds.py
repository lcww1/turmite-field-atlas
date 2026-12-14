"""Copy the four archived finite translating witnesses, using the same pin as source.py."""

from crossing import DATA, read
from pathlib import Path
import os, subprocess

atlas = Path(os.environ["PUB"]) / "turmite-field-atlas"
revision = "1506f68a20a89278f59c2d172ec7a8661a548bd4"
src = "data/short-sweep/two-trillion/families/data/period/"
out = DATA / "period"
out.mkdir(exist_ok=True)
for r in read(DATA / "previous_stops.csv"):
    if r["status"] == "highway":
        for suffix in [".csv", ".seed.csv"]:
            name = r["word"] + suffix
            b = subprocess.check_output(
                ["git", "-C", atlas, "show", f"{revision}:{src}{name}"]
            )
            (out / name).write_bytes(b)
