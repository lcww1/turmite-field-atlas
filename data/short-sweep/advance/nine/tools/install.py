"""Install the Lean overlays in a fresh pinned source export or checkout."""

import csv
import hashlib
import subprocess
import zipfile
from pathlib import Path

base = Path(__file__).resolve().parents[1]
pin = "56b2de7639d43bfc49d7fc929bc225a9afd0a76f"
root = Path.cwd()
if not __debug__:
    raise SystemExit("Enable Python assertions")
if (root / ".git").exists():
    assert (
        subprocess.check_output(["git", "rev-parse", "HEAD"], text=True).strip() == pin
    )
assert (root / "lean-toolchain").read_text().strip() == "leanprover/lean4:v4.34.1"
overlays = {}
with zipfile.ZipFile(base / "prior.zip") as z:
    for f in z.namelist():
        name = Path(f)
        assert (
            name.parts[0] == "TurmiteLean"
            and name.suffix == ".lean"
            and ".." not in name.parts
        )
        overlays[name] = z.read(f)
for f in (base / "lean").rglob("*.lean"):
    rel = f.relative_to(base / "lean")
    assert rel not in overlays
    overlays[rel] = f.read_bytes()
for rel, content in overlays.items():
    f = root / rel
    if f.exists() and f.read_bytes() != content:
        raise SystemExit(f"Different source at {rel}, use a clean source copy")
for manifest in ["inherited", "build"]:
    count = 0
    for row in csv.DictReader((base / "evidence" / (manifest + ".csv")).open()):
        rel = Path(row["module"].replace(".", "/") + ".lean")
        data = overlays[rel] if rel in overlays else (root / rel).read_bytes()
        assert hashlib.sha256(data).hexdigest() == row["source_sha256"], rel
        count += 1
    print("Verified", count, manifest, "sources")
for rel, content in overlays.items():
    f = root / rel
    if not f.exists():
        f.parent.mkdir(exist_ok=True, parents=True)
        with f.open("xb") as stream:
            stream.write(content)
print("Installed or matched", len(overlays), "Lean sources")
