"""Disaggregate provenance, censoring, trajectory classes and individual prediction conditions."""

from collections import Counter, defaultdict
from itertools import combinations
from statistics import fmean
from crossing import DATA, DERIVED, ROOT, FIT, END, read, save
import sys


def group_measures(group, rows):
    h = sum(q["label"] == "highway" for q in rows)
    finish = [q for q in rows if q["label"] != "highway"]
    families = defaultdict(list)
    for q in finish:
        families[q["family"]].append(q)

    def mixed(p, k="label"):
        return len({q[k] for q in p}) > 1

    linked = [p for p in families.values() if len(p) > 1]
    pairs = [pair for f in linked for pair in combinations(f, 2)]

    def count_mix(cut):
        return sum(len({float(q["slope"]) < cut for q in p}) > 1 for p in linked)

    return dict(
        group=group,
        n=len(rows),
        highway=h,
        finishers=len(finish),
        slow=sum(q["label"] == "slow" for q in finish),
        growing=sum(q["label"] == "growing" for q in finish),
        outside_32768=sum(q["beyond_32768"] == "1" for q in finish),
        slow_015=sum(float(q["slope"]) < 0.15 for q in finish),
        slow_0225=sum(float(q["slope"]) < 0.225 for q in finish),
        multi=len(linked),
        mixed=sum(mixed(p) for p in linked),
        mixed_015=count_mix(0.15),
        mixed_0225=count_mix(0.225),
        pairs=len(pairs),
        discordant=sum(mixed(p) for p in pairs),
    )


def census(check):
    main = read(DERIVED / "census.csv")
    assert len(main) == 115
    assert all(
        (q["first_staged_miss"] != "") == (q["beyond_32768"] == "1") for q in main
    )
    subsets = []
    for batch in ["all", "new", "earlier"]:
        data = [q for q in main if batch == "all" or q["source"] == batch]
        for what, rows in [
            ("all", data),
            ("finishers", [q for q in data if q["label"] != "highway"]),
            ("finite", [q for q in data if q["ledger_status"] == "finite"]),
            ("square", [q for q in data if "square" in q["exclusion"]]),
            ("even-runs", [q for q in data if q["exclusion"] == "even cyclic runs"]),
            ("period", [q for q in data if q["period"]]),
            ("fits-board", [q for q in data if q["beyond_32768"] == "0"]),
            ("outside-board", [q for q in data if q["beyond_32768"] == "1"]),
        ]:
            subsets.append(group_measures(batch + "_" + what, rows))
    save(DERIVED / "by-selection.csv", subsets, check)
    print("Census", subsets[0])
    save(
        DERIVED / "by-gap.csv",
        [
            group_measures(str(d), [q for q in main if q["minority_gap"] == str(d)])
            for d in range(1, 6)
        ],
        check,
    )


def rate(values):
    return "%.8f" % fmean(values) if values else ""


def phase(out, check):
    summary = [q for q in read(out / "rules.csv") if q.get("control", "0") == "0"]

    def records(stem):
        return [
            q
            for q in read(out / (stem + ".csv"))
            if q["rule"] in {r["rule"] for r in summary}
        ]

    early = records("early-crossings")
    whole = records("crossings")
    later = records("later-tests")
    closed = records("censored")

    def summarize(group, rules):
        keys = {r["rule"] for r in rules}
        registered = [q for q in early if q["rule"] in keys]
        late = [q for q in whole if q["rule"] in keys and int(q["start"]) > FIT]
        tests = [q for q in later if q["rule"] in keys]
        assert [(q["rule"], q["side"]) for q in tests] == [
            (q["rule"], q["side"]) for q in late
        ]
        locked = [q for q in tests if q["forecast_d"]]
        scored = [q for q in locked if q["gap"]]
        assert len(scored) == sum(int(r["eligible"]) for r in rules)
        hits = sum(int(t["hit"]) for t in scored)
        assert hits == sum(int(r["hits"]) for r in rules)
        rates = [
            int(r["hits"]) / int(r["eligible"]) for r in rules if int(r["eligible"])
        ]
        by_family = defaultdict(list)
        for r in rules:
            if int(r["eligible"]):
                by_family[r["family"]].append(int(r["hits"]) / int(r["eligible"]))

        def open_at(t, kind):
            return sum(
                int(q["horizon"]) == t and q["censored"] == kind and q["rule"] in keys
                for q in closed
            )

        assert all(
            open_at(t, "wait") + open_at(t, "crossing") == len(keys) for t in [FIT, END]
        )
        assert len(registered) == sum(int(r["arrivals"]) for r in rules)
        assert sum(q["joint"] == "1" for q in late) == sum(
            int(t["observed_match"]) for t in tests
        )
        return dict(
            group=group,
            rules=len(keys),
            families=len({q["family"] for q in rules}),
            early_odd=len(registered),
            early_complete=sum(q["gap"] != "" for q in registered),
            early_match=sum(int(q["joint"]) for q in registered),
            early_link=sum(int(q["linked"]) for q in registered),
            early_streak_rules=sum(int(q["links"]) > 0 for q in rules),
            early_w_inset=sum(bool(q["inset"]) for q in rules),
            early_open_crossings=open_at(FIT, "crossing"),
            early_open_waits=open_at(FIT, "wait"),
            spanning=sum(int(r["spanning"]) for r in rules),
            late_odd=len(late),
            late_complete=sum(q["gap"] != "" for q in late),
            late_any_match=sum(int(q["joint"]) for q in late),
            late_links=sum(int(q["linked"]) for q in late),
            late_any_rules=sum(int(q["late_any"]) > 0 for q in rules),
            late_other_d=sum(
                q["forecast_d"] != "" and q["observed_match"] == "1" and q["hit"] != "1"
                for q in tests
            ),
            late_no_d_match=sum(
                q["forecast_d"] == "" and q["observed_match"] == "1" for q in tests
            ),
            late_open_crossings=open_at(END, "crossing"),
            late_open_waits=open_at(END, "wait"),
            scored_rules=len(rates),
            scored_families=len(by_family),
            scored=len(scored),
            hits=hits,
            mean_pair=rate([int(q["hit"]) for q in scored]),
            mean_rule=rate(rates),
            mean_family=rate([fmean(z) for z in by_family.values()]),
            continuation_rules=sum(int(q["continued"] or 0) > 0 for q in rules),
            continuations=sum(int(q["continued"] or 0) for q in rules),
        )

    counts = [summarize("all", summary)]
    for name, rows in [
        ("early link", [q for q in summary if int(q["links"]) > 0]),
        (
            "matches, no link",
            [q for q in summary if int(q["matches"]) > 0 and int(q["links"]) == 0],
        ),
        ("no early match", [q for q in summary if not q["inset"]]),
        ("last streak linked", [q for q in summary if int(q["last_streak"] or 0) > 1]),
        ("last streak single", [q for q in summary if q["last_streak"] == "1"]),
    ]:
        counts.append(summarize(name, rows))
    for family in sorted({q["family"] for q in summary}):
        counts.append(summarize(family, [q for q in summary if q["family"] == family]))
    save(out / "rates.csv", counts, check)
    passes = []
    for key in [
        "duration",
        "ordered",
        "raw",
        "pose",
        "within_box",
        "field",
        "penultimate",
        "writes",
        "arrival",
        "entry_shift",
        "hit",
    ]:
        for name, items in [
            ("completed", [q for q in later if q["forecast_d"] and q["gap"]]),
            ("open", [q for q in later if q["forecast_d"] and not q["gap"]]),
        ]:
            v = Counter(q[key] for q in items)
            assert set(v) <= set(("", "0", "1"))
            passes.append(
                dict(
                    interval=name,
                    test=key,
                    n=len(items),
                    yes=v["1"],
                    no=v["0"],
                    unseen=v[""],
                )
            )
    save(out / "conditions.csv", passes, check)
    streaks = []
    for rule in summary:
        w = rule["rule"]
        for t, rows in [(FIT, early), (END, whole)]:
            seq = [q for q in rows if q["rule"] == w]
            for j, z in enumerate(seq):
                if z["joint"] != "1" or (
                    j + 1 < len(seq) and seq[j + 1]["linked"] == "1"
                ):
                    continue
                n = int(z["streak"])
                start = seq[j + 1 - n]
                streaks.append(
                    dict(
                        rule=w,
                        family=rule["family"],
                        horizon=t,
                        inset=z["inset"],
                        first_side=start["side"],
                        last_side=z["side"],
                        length=n,
                        first_t=start["start"],
                        end_t=int(z["start"]) + int(z["gap"]),
                        ends_at_last_completed=int(
                            j == len(seq) - 1 or not seq[j + 1]["gap"]
                        ),
                    )
                )
    if streaks:
        save(out / "streaks.csv", streaks, check)
    print(out.name, counts[0])


if __name__ == "__main__":
    check = "--check" in sys.argv
    census(check)
    for out in (DERIVED, ROOT / "replication"):
        phase(out, check)
