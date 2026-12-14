"""Read-only audit with Python 3.10 or later and the standard library."""

from pathlib import Path
import subprocess, sys

root = Path(__file__).resolve().parent
if not __debug__ or sys.version_info < (3, 10):
    raise SystemExit("Run using ordinary Python 3.10+ with assertions enabled")
sys.path.insert(0, str(root / "src"))
from quality import manifest
from crossing import DATA, ROOT, read
import datetime as dt

print("Manifest entries", manifest(root / "SHA256SUMS"), flush=True)


def clock(t):
    return dt.datetime.fromisoformat(t.strip().replace("Z", "+00:00"))


def stamp(p):
    return clock(p.read_text())


times = read(DATA / "timings.csv")


def when(job, k, rule=None):
    return [
        clock(q["utc"])
        for q in times
        if q["job"] == job and q["stage"] == k and (rule is None or q["rule"] == rule)
    ]


first = {
    r["rule"]
    for r in read(DATA / "two-minority-turns.csv")
    if r["in_138"] == "0" and r["length"] == "12" and r["minority_gap"] == "2"
}
candidates = {r["word"] for r in read(DATA / "new_stops.csv")}
assert len(candidates) == 69 and len(first) == 12
assert stamp(root / "frozen.utc") < min(when("census", "start"))
for w in candidates:
    (a,) = when("census", "start", w)
    (b,) = when("census", "done", w)
    assert a < b
assert max(when("census", "done", w)[0] for w in first) < min(
    when("census", "start", w)[0] for w in candidates - first
)
assert max(when("census", "done")) < min(when("primary", "training_first"))
assert max(when("primary", "testing_last")) < min(when("secondary", "training_first"))
assert stamp(root / "replication" / "frozen.utc") < min(
    when("primary", "training_first")
)
for batch, folder in [("primary", DATA), ("secondary", root / "replication")]:
    prediction = stamp(folder / "prediction.utc")
    for r in read(folder / "predictions.csv"):
        w = r["rule"]
        (a,) = when(batch, "training_first", w)
        (b,) = when(batch, "training_last", w)
        (c,) = when(batch, "testing_first", w)
        (d,) = when(batch, "testing_last", w)
        assert a <= b < prediction < c <= d, w
pilot = root / "followup"
manifest(pilot / "design.sha256")
assert (
    stamp(pilot / "frozen.utc") < stamp(pilot / "start.utc") < stamp(pilot / "end.utc")
)
assert max(when("secondary", "testing_last")) < stamp(pilot / "start.utc")
print("Local phase order and prediction timestamps agree.", flush=True)
for file, args in [
    ("quality", []),
    ("challenges", []),
    ("golly", []),
    ("tables", ["--check"]),
    ("measures", ["--check"]),
    ("figures", ["--check"]),
    ("followup", ["--check"]),
    ("burst", ["--check"]),
    ("detour", ["--check"]),
    ("detour_figure", ["--check"]),
    ("boundary", ["--check"]),
    ("boundary_figure", ["--check"]),
]:
    subprocess.run(
        [sys.executable, "-B", root / "src" / (file + ".py"), *args], check=True
    )
print("Portable checks passed. Full physical reruns require the native programs.")
