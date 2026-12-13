"""Run all portable checks on the extracted evidence with Python 3.11+."""

from pathlib import Path
import subprocess, sys, hashlib, csv

root = Path(__file__).resolve().parent
if not __debug__:
    raise ValueError("Verification needs assertions")


def verify(directory, script):
    print("Checking", directory, script, flush=True)
    subprocess.run([sys.executable, "-B", script], cwd=root / directory, check=True)


def rows(p):
    with (root / p).open() as f:
        return list(csv.DictReader(f))


def hashes():
    for a in (root / "MANIFEST.sha256").read_text().splitlines():
        key, name = a.split("  ", 1)
        assert hashlib.sha256((root / name).read_bytes()).hexdigest() == key, name


hashes()
for d, s in [
    ("entry", "src/verify.py"),
    ("families", "verify.py"),
    ("squares", "verify.py"),
    ("crosscheck", "verify.py"),
    ("crosscheck/controls", "verify.py"),
    ("archive", "src/local.py"),
    ("archive", "src/summary.py"),
    ("forecast", "analysis/src/audit.py"),
]:
    verify(d, s)
baselines = {r["word"]: r for r in rows("families/data/stops.csv")}
endpoints = {r["rule"]: r for r in rows("forecast/analysis/tables/endpoint.csv")}
sub = {
    r["word"]: r
    for r in rows("crosscheck/controls/compatible.csv")
    if r["paired92"] == "True"
}
assert len(sub) == 7 and all(endpoints[w]["regime"] == "compact" for w in sub)
for r in rows("archive/summary.csv"):
    w = r["word"]
    if w in endpoints:
        folder = "forecast/analysis/late/"
        assert endpoints[w]["regime"] == "highway"
    else:
        folder = "families/data/period/"
        assert (
            baselines[w]["status"] == "highway"
            and baselines[w]["period"] == r["period"]
        )
    ref = (root / (folder + w + ".csv")).read_bytes()
    trace = next((root / "archive").glob("**/periods/" + w + ".csv"))
    assert ref == trace.read_bytes()
print("All portable checks and joins passed.")
