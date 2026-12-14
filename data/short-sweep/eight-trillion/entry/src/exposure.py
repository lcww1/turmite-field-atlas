"""Preserve first-pass resource stops and machine dispatch times."""

from pathlib import Path
import sys
from compare import rows, save
from run import hashed


def make(root):
    events = []
    changed = []
    for stage in ("landmark", "follow"):
        for row in rows(stage + ".csv"):
            i = row["id"]
            final = root / stage
            first = root / ("original-" + stage)
            retry = (first / (i + ".csv")).exists()
            if not retry:
                first = final
            start = rows(first / (i + ".csv"))[-1]
            if retry:
                changed.extend(
                    dict(stage=stage, id=i, **r) for r in rows(first / (i + ".csv"))
                )
            done = (first / (i + ".done")).read_text().split()
            event = final / (i + ".log.gz")
            events.append(
                dict(
                    stage=stage,
                    id=i,
                    word=row["word"],
                    period_ceiling=65536,
                    first_stop=start["stop"],
                    first_clock=start["clock"],
                    first_area=start["area"],
                    first_completed=done[3],
                    first_events=start["events"],
                    first_gzip_sha256=done[2],
                    repeat_ceiling=262144 if retry else "",
                    accepted_stop=row["stop"],
                    accepted_clock=row["clock"],
                    accepted_period=row["period"],
                    ledger_sha256=hashed(event),
                )
            )
    save("exposure.csv", events)
    if changed:
        save("first-guards.csv", changed)


if __name__ == "__main__":
    make(Path(sys.argv[1]))
