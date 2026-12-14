"""Check numeric claims in report.md against the packed tables."""

from collections import Counter
from compare import rows


def total(records, k):
    return sum(int(q[k]) for q in records)


def class_count(records, period=None):
    return Counter(
        q["status"] for q in records if period is None or int(q["period"]) == period
    )


def checks():
    first = rows("landmark.csv")
    second = rows("follow.csv")
    risk = [q for q in first if q["stop"] == "budget"]
    exits = [q for q in second if q["stop"] == "highway"]
    finite = [q for q in second if q["stop"] == "budget"]
    assert (
        len(first) == 384
        and len(risk) == 187
        and len(exits) == 72
        and len(finite) == 115
    )
    assert class_count(first) == dict(target=2, drawing=10, other=185, finite=187)
    assert class_count(first, 272) == dict(target=2, drawing=6, other=10)
    assert class_count(second) == dict(drawing=12, other=60, finite=115)
    assert class_count(second, 272) == dict(drawing=11, other=10)
    assert {q["id"]: int(q["path"]) for q in first if q["status"] == "target"} == {
        "03-5": 36027059,
        "32-6": 869556924,
    }
    assert [
        (q["id"], q["period"])
        for q in second
        if q["status"] == "drawing" and q["period"] != "272"
    ] == [("32-5", "296")]
    assert (
        max(int(q["letter35"]) for q in first) == 6107
        and min(int(q["letter35"]) for q in first) > 0
    )
    assert len({q["parent"] for q in risk}) == 42
    assert len({q["parent"] for q in exits}) == 32
    assert len({q["parent"] for q in finite}) == 27
    assert all(q["score_status"] == "finite" and q["open_unique"] == "0" for q in risk)
    assert total(risk, "full_check") == 46
    assert total(risk, "events") == 11289940 and total(risk, "blocked") == 1418993
    assert (
        min(int(q["match"]) for q in risk) == 69
        and max(int(q["match"]) for q in risk) == 147
    )
    assert (
        min(int(q["edits"]) for q in risk) == 1
        and max(int(q["edits"]) for q in risk) == 26708
    )
    assert sum(int(q["failed_move"]) <= 10**9 for q in second) == 83
    assert min((int(q["path"]), q["id"]) for q in exits) == (1024397516, "05-5")
    assert max((int(q["path"]), q["id"]) for q in exits) == (9621860687, "16-7")
    for k, value in (
        ("clock", 1491156520000),
        ("events", 45653318),
        ("blocked", 5644199),
    ):
        assert total(first, k) + total(second, k) - total(risk, k) == value
    assert total(second, "events") - total(risk, "events") == 30164305
    assert all(q["path"] == "-1" and int(q["clock"]) == 10**10 for q in finite)
    a = rows("landmark-independent.csv")
    b = rows("follow-independent.csv")
    assert total(a, "wide_windows") == 187 and total(b, "wide_windows") == 302
    assert all(q["wide_candidate"] == "0" for q in a + b)
    exposure = rows("exposure.csv")
    assert len(exposure) == 571 and all(
        q["period_ceiling"] == "65536" for q in exposure
    )
    upgraded = [q for q in exposure if q["repeat_ceiling"]]
    assert len(upgraded) == 1
    r = upgraded[0]
    assert r["id"] == "21-3" and r["stage"] == "landmark"
    assert (r["first_stop"], r["first_clock"], r["repeat_ceiling"]) == (
        "resource",
        "688375405",
        "262144",
    )
    assert (r["accepted_stop"], r["accepted_clock"], r["accepted_period"]) == (
        "highway",
        "24250000",
        "197076",
    )
    assert all(
        q["verdict"] == "inconclusive"
        and int(q["pairs"]) == 0
        and q["undefined_draws"] == "20000"
        for q in rows("score.csv")
    )
    print("Counts in the report, exposure and repeat-screen coverage checked.")
