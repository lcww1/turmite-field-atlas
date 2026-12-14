"""Offline verification. Reconstruct the frozen panel and recompute scores and geometry."""

from collections import defaultdict, Counter
from pathlib import Path
from design import data, build, digest
from compare import rows, formatted, verify_projection
from collect import summary, cohere
from score import all_tables, paired

if not __debug__:
    raise RuntimeError("Run without -O")


def check_manifest(p):
    for line in Path(p).read_text().splitlines():
        signature, file = line.split("  ", 1)
        assert digest(file) == signature, file


def extract(table, key="id"):
    return {r[key]: r for r in table}


def group(path):
    indexed = defaultdict(list)
    if Path(path).is_file():
        for q in rows(path):
            indexed[q["id"]].append(q)
    return indexed


def stage_check(stage, initial=None):
    target = (data / "turns.txt").read_text().strip()
    panel = rows(data / "panel.csv")
    if initial is not None:
        panel = [r for r in panel if initial[r["id"]]["stop"] == "budget"]
    samples = group(stage + "-samples.csv.gz")
    traces = group(stage + "-traces.csv.gz")
    strips = group(stage + "-strips.csv.gz")
    if stage == "landmark" and Path("long-period/period.csv.gz").is_file():
        for q, m in zip(rows("long-period/period.csv.gz"), traces["21-3"], strict=True):
            assert {"id": "21-3", **q} == m
    proof = extract(rows(stage + "-independent.csv"))
    assert set(samples) == set(proof) == {r["id"] for r in panel}
    status = []
    for r in panel:
        i = r["id"]
        path = samples[i]
        q = path[-1]
        test = proof[i]
        record = summary(r, q, traces[i], target)
        status.append(record)
        assert (
            test["word"] == r["word"]
            and test["result"] == "pass"
            and len(path) == int(test["n_samples"])
        )
        assert int(test["target"]) == int(record["status"] == "target")
        assert test["wide_candidate"] == "0"
        assert (
            int(test["future_tests"]) > 0
            if q["stop"] == "highway"
            else test["future_tests"] == "0"
        )
        assert all(q[k] == test[k] for k in ("events", "clock", "period", "blocked"))
        assert all(
            int(a["clock"]) < int(b["clock"])
            and all(
                int(a[k]) <= int(b[k]) for k in ("events", "blocked", "area", "match")
            )
            for a, b in zip(path, path[1:])
        )
        assert len(test["ledger_sha256"]) == 64
        for s in path:
            assert s["unique_turns"] == "29" and int(s["events"]) >= int(s["blocked"])
            if int(s["failed_move"]):
                assert 29 <= int(s["match"]) < int(s["failed_move"]) <= int(s["clock"])
                assert (
                    int(s["edits"]) == -1 if s["mirror"] == "1" else int(s["edits"]) > 0
                )
                assert int(s["expected"]) == (
                    (target[int(s["failed_phase"])] == "R") ^ int(s["mirror"])
                )
                assert int(s["expected"]) != int(r["word"][int(s["read"])] == "R")
            if int(s["open_length"]) >= 29:
                assert 0 <= int(s["open_phase"]) < 272 and int(s["open_mirror"]) in (
                    0,
                    1,
                )
        if int(q["failed_move"]):
            z = next(
                z
                for z in strips[i]
                if z["kind"] == "longest"
                and int(z["clock"]) + 1 == int(q["failed_move"])
            )
            assert int(z["edits"]) == int(q["edits"]) and z["run"] == q["match"]
            assert all(
                z[k] == q[rhs]
                for k, rhs in [
                    ("x", "read_x"),
                    ("y", "read_y"),
                    ("phase", "failed_phase"),
                    ("mirror", "mirror"),
                    ("heading", "incoming"),
                    ("read", "read"),
                ]
            )
        for z in strips[i]:
            verify_projection(r["word"], target, z, z["colours"])
    assert formatted(status) == Path(stage + ".csv").read_text()
    print(
        stage,
        len(panel),
        "cases",
        Counter(q["status"] for q in status),
        cohere(status),
        "exposure paths",
    )
    return status


def synthetic():
    # One observed target, two finite negatives, one blocked case, a
    # competing later exit and a no-attempt case in parent one.
    q = []
    for j in range(1, 49):
        for k in range(8):
            outcome = (
                (
                    "later_target",
                    "finite",
                    "finite",
                    "later_other",
                    "finite",
                    "finite",
                    "prior_target",
                    "prior_drawing",
                )[k]
                if j == 1
                else "prior_other"
            )
            q.append(
                dict(
                    parent=j,
                    outcome=outcome,
                    score_status=(
                        "finite",
                        "finite",
                        "finite",
                        "finite",
                        "blocked",
                        "none",
                        "exit",
                        "exit",
                    )[k],
                    landmark_edits=[2, 2, 3, 8, -1, -1, -1, -1][k],
                    landmark_match=[70, 80, 70, 95, 90, 0, 5, 10][k],
                )
            )
    primary = paired(q, "primary")
    assert (
        primary[0]["pairs"],
        primary[0]["edit_wins"],
        primary[0]["length_wins"],
    ) == (2, 1.5, 0.5)
    assert paired(q, "competing_as_negative")[0]["pairs"] == 3
    assert paired(q, "blocked_and_missing")[0]["pairs"] == 4


def main():
    for name in ("PROTOCOL.sha256", "FROZEN.sha256", "ENGINE.sha256"):
        check_manifest(name)
    synthetic()
    panel, draws, target = build()
    assert formatted(panel) == (data / "panel.csv").read_text()
    assert formatted(draws) == (data / "draws.csv").read_text()
    assert target == (data / "turns.txt").read_text().strip()
    print(len(panel), "prepared starts verified")
    if not Path("landmark.csv").is_file():
        return
    first = stage_check("landmark")
    if Path("LANDMARK.sha256").is_file():
        check_manifest("LANDMARK.sha256")
    if not Path("follow.csv").is_file():
        return
    second = stage_check("follow", extract(first))
    a = group("landmark-samples.csv.gz")
    b = group("follow-samples.csv.gz")
    for i in b:
        assert len(b[i]) > len(a[i])
        assert all(
            {**x, "stop": "same"} == {**y, "stop": "same"} for x, y in zip(a[i], b[i])
        )
    for name, records in all_tables(rows("landmark.csv"), rows("follow.csv")).items():
        assert formatted(records) == Path(name).read_text(), name
    if Path("exits.csv").exists():
        import exits

        exits.verify()
    if Path("dispatch.csv").exists():
        import history

        history.audit()
        import check_report

        check_report.checks()
    if Path("examples/orders.csv").is_file():
        import rivals

        rivals.verify()
    if Path("examples/blank-replay.csv").is_file():
        import interventions

        interventions.verify()
    if Path("SHA256SUMS").is_file():
        check_manifest("SHA256SUMS")
    print(
        "Paired outcomes, blocked labels, scores, all bootstrap intervals and hashes checked."
    )


if __name__ == "__main__":
    main()
