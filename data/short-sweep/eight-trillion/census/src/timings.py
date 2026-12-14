"""Retain chronology separately from all observations. Use on original workspace only."""

from crossing import DATA, ROOT, read, save
from pathlib import Path
import datetime as dt, sys

work = Path(sys.argv[1]).resolve()
times = []
for line in (work / "census.log").read_text().splitlines():
    t, k, *parts = line.split()
    if k in ("start", "done"):
        for w in parts if k == "start" else parts[:1]:
            times.append(
                dict(job="census", stage=k, rule=w, utc=t, source="launcher_log")
            )
for folder, dest, batch in [
    (work, DATA, "primary"),
    (work / "extra", ROOT / "replication", "secondary"),
]:
    for item in read(dest / "predictions.csv"):
        w = item["rule"]
        for stage, files in [
            ("training", ["checks", "events", "ledger"]),
            ("testing", ["csv", "samples"]),
        ]:
            for bound, func in [("first", min), ("last", max)]:
                fs = [folder / stage / (w + "." + ext) for ext in files]
                if bound == "first":
                    t = min(
                        f.stat().st_birthtime
                        if hasattr(f.stat(), "st_birthtime")
                        else f.stat().st_mtime
                        for f in fs
                    )
                else:
                    t = max(f.stat().st_mtime for f in fs)
                timestamp = dt.datetime.fromtimestamp(t, dt.timezone.utc).isoformat()
                times.append(
                    dict(
                        job=batch,
                        stage=stage + "_" + bound,
                        rule=w,
                        utc=timestamp,
                        source="file_time",
                    )
                )
save(DATA / "timings.csv", sorted(times, key=lambda r: r["utc"]))
