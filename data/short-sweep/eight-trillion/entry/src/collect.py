"""Build either the landmark freeze or the follow-up evidence independently."""

from pathlib import Path
import sys
from collections import Counter
import csv
from design import data
from run import hashed, now
from compare import save, rows, route, verify_trace

csv.field_size_limit(2**25)
fields = [
    "word",
    "clock",
    "n_samples",
    "retained_records",
    "wide_windows",
    "wide_candidate",
    "period",
    "future_tests",
    "target",
    "events",
    "blocked",
    "result",
]


def summary(r, q, tr, target):
    info = {"budget": "finite", "resource": "resource", "highway": "candidate"}[
        q["stop"]
    ]
    phase = mirror = ""
    if info == "candidate":
        verify_trace(q, tr, r)
        info, phase, mirror = route(r["word"], tr, target)
        assert int(q["path"]) <= int(q["pose"]) <= int(q["full"]) <= int(q["clock"])
    else:
        assert not tr
    event = (
        "none"
        if not int(q["failed_move"])
        else "blocked"
        if int(q["mirror"])
        else "finite"
    )
    state = (
        "exit"
        if q["stop"] == "highway"
        else "resource"
        if q["stop"] == "resource"
        else event
    )
    return dict(
        **r,
        stop=q["stop"],
        clock=q["clock"],
        status=info,
        period=q["period"],
        dx=q["dx"],
        dy=q["dy"],
        path=q["path"],
        pose=q["pose"],
        full=q["full"],
        target_phase=phase,
        turn_mirror=mirror,
        area=q["area"],
        match=q["match"],
        failed_move=q["failed_move"],
        edits=q["edits"],
        event=event,
        score_status=state,
        open_unique=int(int(q["open_length"]) >= 29),
        open_length=q["open_length"],
        open_phase=q["open_phase"],
        open_mirror=q["open_mirror"],
        events=q["events"],
        blocked=q["blocked"],
        letter33=q["letter33"],
        letter34=q["letter34"],
        letter35=q["letter35"],
    )


def cohere(roster):
    groups = {}
    for q in roster:
        n = max(i for i in range(32, 36) if i == 32 or int(q["letter" + str(i)]) > 0)
        key = q["word"][:n]
        if key in groups:
            old = groups[key]
            assert (
                q["clock"] == old["clock"]
                and q["status"] == old["status"]
                and q["area"] == old["area"]
            )
        groups[key] = q
    return len(groups)


def build(root, stage):
    assert stage in ("landmark", "follow")
    base = root / stage
    audit = root / ("proof-" + stage)
    panel = rows(data / "panel.csv")
    if stage == "follow":
        eligible = {q["id"] for q in rows("landmark.csv") if q["stop"] == "budget"}
        panel = [r for r in panel if r["id"] in eligible]
    target = (data / "turns.txt").read_text().strip()
    status = []
    samples = []
    traces = []
    proofs = []
    strips = []
    for row in panel:
        i = row["id"]
        physical = rows(base / (i + ".csv"))
        last = physical[-1]
        marker = (base / (i + ".done")).read_text().split()
        assert hashed(base / (i + ".csv")) == marker[1]
        times = (audit / (i + ".pass")).read_text().splitlines()
        test = dict(zip(fields, times[1].split(","), strict=True))
        assert test["result"] == "pass" and int(test["n_samples"]) == len(physical)
        assert test["word"] == row["word"]
        for k in ("clock", "blocked", "period", "events"):
            assert last[k] == test[k]
        tr = rows(base / (i + ".trace")) if last["stop"] == "highway" else []
        event = summary(row, last, tr, target)
        assert int(test["target"]) == int(event["status"] == "target")
        status.append(event)
        samples.extend(dict(id=i, **q) for q in physical)
        traces.extend(dict(id=i, **q) for q in tr)
        strips.extend(dict(id=i, **q) for q in rows(audit / (i + ".approaches")))
        proofs.append(
            dict(
                id=i,
                **test,
                primary_done=marker[3],
                replay_done=times[2],
                ledger_sha256=marker[2],
                ledger_bytes=(base / (i + ".log.gz")).stat().st_size,
            )
        )
    print(
        stage,
        "cases",
        len(panel),
        "outcomes",
        Counter(z["status"] for z in status),
        "score",
        Counter(z["score_status"] for z in status),
        "exposure paths",
        cohere(status),
    )
    print(
        "events",
        sum(int(z["events"]) for z in proofs),
        "candidates",
        Counter(z["wide_candidate"] for z in proofs),
    )
    save(stage + ".csv", status)
    save(stage + "-samples.csv.gz", samples)
    if traces:
        save(stage + "-traces.csv.gz", traces)
    save(stage + "-independent.csv", proofs)
    if strips:
        save(stage + "-strips.csv.gz", strips)
    Path(stage + ".utc").write_text(now() + "\n")


if __name__ == "__main__":
    build(Path(sys.argv[1]), sys.argv[2])
