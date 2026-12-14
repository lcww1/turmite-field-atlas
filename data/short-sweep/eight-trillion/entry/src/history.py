"""Consolidate clock timestamps and command-run digests from the local supervisor logs."""

from pathlib import Path
from datetime import datetime
import sys
from compare import rows, save


def publish(folder):
    timing = []
    programs = []
    for stage, source, proof in [
        ("landmark", "landmark", "audit1"),
        ("follow", "follow", "audit2"),
    ]:
        a = [
            line.split()
            for line in (folder / (source + ".log")).read_text().splitlines()
        ]
        b = [
            line.split()
            for line in (folder / (proof + ".log")).read_text().splitlines()
        ]
        assert a[-1][1] == b[-1][1] == "complete"
        begin = {q[1]: q[0] for q in a if len(q) > 2 and q[2] == "start"}
        finish = {
            q[1]: q[0]
            for q in a
            if len(q) == 7 and q[2] in ("resource", "budget", "highway")
        }
        entered = {q[1]: q[0] for q in b if len(q) > 2 and q[2] == "start"}
        checked = {q[1]: q[0] for q in b if len(q) > 2 and q[2].endswith(",pass")}
        assert begin.keys() == finish.keys() == entered.keys() == checked.keys()
        for i in sorted(begin):
            timing.append(
                dict(
                    stage=stage,
                    id=i,
                    initial_start=begin[i],
                    initial_stop=finish[i],
                    check_start=entered[i],
                    check_stop=checked[i],
                )
            )
        programs.append(
            dict(
                stage=stage,
                dispatch=a[0][0],
                initial_complete=a[-1][0],
                audit_dispatch=b[0][0],
                audit_complete=b[-1][0],
                primary_sha256=a[0][3 if stage == "landmark" else 1],
                audit_sha256=b[0][3],
            )
        )
    save("dispatch.csv", programs)
    save("timing.csv", timing)


def audit():
    events = rows("timing.csv")
    coverage = rows("exposure.csv")
    phases = rows("dispatch.csv")
    frozen = Path("scores-frozen.utc").read_text().strip()
    assert phases[0]["audit_complete"] <= frozen < phases[1]["dispatch"]
    group = {(r["stage"], r["id"]): r for r in coverage}
    labels = {(s, q["id"]): q for s in ("landmark", "follow") for q in rows(s + ".csv")}
    verified = {
        (s, q["id"]): q
        for s in ("landmark", "follow")
        for q in rows(s + "-independent.csv")
    }
    assert set(group) == set(labels) == set(verified) and len(events) == len(group)
    for r in events:
        key = r["stage"], r["id"]
        q = group[key]
        assert (
            r["initial_start"]
            <= r["initial_stop"]
            <= r["check_start"]
            <= r["check_stop"]
        )
        assert q["accepted_clock"] == labels[key]["clock"]
        assert q["accepted_period"] == labels[key]["period"]
        assert q["ledger_sha256"] == verified[key]["ledger_sha256"]
        assert (
            r["initial_stop"] == q["first_completed"]
            or abs(
                (
                    datetime.fromisoformat(r["initial_stop"])
                    - datetime.fromisoformat(q["first_completed"])
                ).total_seconds()
            )
            <= 1
        )
        if key[0] == "follow":
            assert r["initial_start"] > frozen
    print("Timing and detector coverage checked for", len(events), "stage records.")


if __name__ == "__main__":
    publish(Path(sys.argv[1]))
    audit()
