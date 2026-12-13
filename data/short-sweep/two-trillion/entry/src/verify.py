"""Offline arithmetic and reduced-witness checks, without the long blank runs."""

from collections import defaultdict, Counter
import hashlib
from pathlib import Path
from compare import rows, formatted, summaries, parents, pair_table
from freeze import generate, roles

if not __debug__:
    raise RuntimeError("Use normal Python without optimisation")


def verify_projection(w, target, z, colours):
    """Independent finite check of the edit distance to one prescribed route."""
    p = len(target)
    m = len(w)
    phase = int(z["phase"])
    swap = int(z["mirror"])
    h = int(z["heading"])
    signed = target if not swap else target.translate(str.maketrans("LR", "RL"))
    route = (signed * 2)[phase : phase + p]
    x = y = 0
    events = []
    for i, a in enumerate(route):
        events.append((x, y, i, a))
        h = (h + (1 if a == "R" else -1)) % 4
        x += (0, 1, 0, -1)[h]
        y += (1, 0, -1, 0)[h]
    assert (x, y, h) == (int(z["east"]), int(z["north"]), int(z["heading"]))
    assert abs(x) == abs(y) == 2
    byline = defaultdict(list)
    for u, v, i, a in events:
        k = u // x
        byline[u - x * k, v - y * k].append((k, i, a))
    if swap:
        assert colours == "blocked" and w[0] == "L" and int(z["edits"]) == -1
        assert all(
            min((-k, i, a) for k, i, a in group)[2] == "R" for group in byline.values()
        )
        assert w[int(z["read"])] != route[0]
        return
    vectors = colours.split(".")
    assert len(vectors) == len(byline) + 1 and not vectors[-1]
    nonzero = bad = zero = bulk = 0
    next_fail = []
    read = change = -1
    for key, line in zip(sorted(byline), vectors[:-1]):
        dep = byline[key]
        assert not line.endswith("0")
        low = min(k for k, _, _ in dep)
        high = max(k for k, _, _ in dep)
        values = [int(a, 36) for a in line]
        assert all(0 <= c < m for c in values)
        # Beyond the last nonzero and the last change in support,
        # the same full chronological turns always begin with colour zero.
        for level in range(low, max(high + 1, low + len(values)) + 1):
            c = values[level - low] if level - low < len(values) else 0
            nonzero += bool(c)
            todo = sorted(((level - k) * p + i + 1, a) for k, i, a in dep if k <= level)
            required = "".join(a for _, a in todo)
            source = w * (2 + len(required) // m)
            miss = next(
                (j for j, (_, a) in enumerate(todo) if source[c + j] != a), None
            )
            if miss is None:
                continue
            assert c or level < high
            bad += 1
            zero += c == 0
            bulk += level >= high
            replacement = source.find(required)
            assert 0 <= replacement < m
            first = todo[miss][0]
            if first == 1:
                assert read < 0
                read, change = c, replacement
            else:
                next_fail.append(first)
    assert [nonzero, bad, zero, bulk, read, change, min(next_fail, default=0)] == [
        int(z[k])
        for k in [
            "nonzero",
            "edits",
            "zero_edits",
            "bulk_edits",
            "read",
            "first_edit",
            "next_failure",
        ]
    ]
    assert (bad == 0) == (z["kind"] == "entrance")


def main():
    for name in ("FROZEN.sha256", "EDIT-PLAN.sha256", "SHA256SUMS"):
        if name != "FROZEN.sha256" and not Path(name).exists():
            continue
        for line in Path(name).read_text().splitlines():
            digest, file = line.split("  ", 1)
            assert hashlib.sha256(Path(file).read_bytes()).hexdigest() == digest, file
    assert formatted(list(generate())) == Path("data/roster.csv").read_text()
    roster = rows("data/roster.csv")
    byid = {r["number"]: r for r in roster}
    assert len(roster) == len(byid) == 431
    assert sum(bool(q["panel"] and q["arm"]) for q in roster) == 9
    samples = defaultdict(list)
    for s in rows("samples.csv.gz"):
        n = s.pop("number")
        samples[n].append(s)
    confirmed = rows("independent.csv")
    assert len(confirmed) == len(roster)
    seen = set()
    for q in confirmed:
        n = q["number"]
        assert n not in seen
        seen.add(n)
        path = samples[n]
        record = path[-1]
        r = byid[n]
        assert q["word"] == r["word"] and q["replayed"] == record["clock"]
        assert q["verified_period"] == record["period"] and q["result"] == "pass"
        assert int(q["samples"]) == len(path)
        assert (
            int(q["future_checks"]) > 0
            if q["verified_period"] != "0"
            else int(q["future_checks"]) == 0
        )
        assert int(q["failures_checked"]) == len(
            {z["failed_move"] for z in path if z["failed_move"] != "0"}
        )
        assert int(q["extended_windows"]) == sum(
            int(z["clock"]) in [10**9, 10**10] and z["stop"] != "highway" for z in path
        )
        assert all(
            int(a["clock"]) < int(b["clock"])
            and int(a["area"]) <= int(b["area"])
            and int(a["match"]) <= int(b["match"])
            for a, b in zip(path, path[1:])
        )
        for e in path:
            assert int(e["area"]) <= int(e["clock"]) + 1
            if int(e["match"]) > 0:
                assert int(e["match"]) >= int(e["unique_turns"]) and 0 <= int(
                    e["previous_write"]
                ) < int(e["failed_move"]) <= int(e["clock"])
                assert (r["word"][int(e["read"])] == "R") != int(e["expected"])
                assert (
                    (r["turns"][int(e["failed_phase"])] == "R") ^ int(e["mirror"])
                ) == int(e["expected"])
    assert seen == set(samples) == set(byid)
    traces = {p.stem: rows(p) for p in Path("traces").glob("*.csv")}
    table = summaries(roster, roles, samples, traces)
    summary = {r["number"]: r for r in table}
    assert set(traces) == {q["number"] for q in table if q["stop"] == "highway"}
    for fname, records in [
        ("walks", table),
        ("parents", parents(table)),
        ("pairs", pair_table(table)),
    ]:
        assert formatted(records) == Path(fname + ".csv").read_text(), fname
    positives = rows("data/matched.csv")
    for a in positives:
        q = summary[a["volunteer_number"]]
        assert q["panel"] == "positive" and q["status_1e9"] == "target"
        assert all(q[k] == a["volunteer_" + k] for k in ("path", "pose", "full"))
        assert q["period"] == a["period"]
        assert int(q["dy"]) == int(a["dy"])
        assert int(q["dx"]) == int(a["dx"]) * (
            1 if a["volunteer_word"][0] == "L" else -1
        )

    def key(z):
        return z["number"], z["kind"], z["clock"]

    attempts = {key(q): q for q in rows("approaches.csv")}
    witnesses = rows("witnesses.csv.gz")
    hit_ids = {r["number"] for r in confirmed if r["target"] == "1"}
    assert hit_ids == {
        r["number"] for r in table if "target" in (r["status_1e9"], r["status_1e10"])
    }
    assert {key(v) for v in witnesses} == {k for k in attempts if k[0] in hit_ids}
    for n in hit_ids:
        assert (n, "entrance", summary[n]["pose"]) in attempts
    for a in witnesses:
        q = attempts[key(a)]
        r = byid[a["number"]]
        verify_projection(r["word"], r["turns"], q, a["colours"])
    if Path("edits.csv").is_file():
        checks = rows("edits.csv")
        strips = {key(r): r for r in rows("edit-strips.csv.gz")}
        selected = set()
        for n, path in samples.items():
            s = path[-1]
            if s["stop"] != "budget" or not int(s["match"]):
                continue
            K = (n, "longest", str(int(s["failed_move"]) - 1))
            if attempts[K]["edits"] == "1" or int(s["match"]) >= 180:
                selected.add(K)
        assert selected == set(strips) == {key(q) for q in checks}
        for q in checks:
            K = key(q)
            a = attempts[K]
            assert all(q[k] == v for k, v in a.items())
            assert (
                (int(q["edits"]) == 1)
                == (q["verdict"] == "permanent")
                == (int(q["closure_tests"]) > 0)
            )
            assert q["first_failure"] == a["next_failure"]
            verify_projection(
                q["word"], byid[q["number"]]["turns"], q, strips[K]["colours"]
            )
        print("Verified", len(checks), "selected edit strips.")
    if Path("repair-checks.csv").exists():
        import repair

        repair.check()
    if Path("signals.csv").exists():
        import signals

        signals.check()
    if Path("context-blocks.csv.gz").exists():
        totals = defaultdict(lambda: [0, 0])
        block_ids = set()
        for b in rows("context-blocks.csv.gz"):
            n = b["number"]
            x, y, d, v = map(int, [b["east"], b["north"], b["departed"], b["nonzero"]])
            assert (
                x % 16 == 0 and y % 16 == 0 and -2560 <= x < 2560 and -2560 <= y < 2560
            )
            assert 0 < d <= 256 and 0 <= v <= d and (n, x, y) not in block_ids
            block_ids.add((n, x, y))
            totals[n][0] += d
            totals[n][1] += v
        assert dict(totals) == {
            "310716746": [6194366, 5984222],
            "221959861": [8184950, 7895988],
        }
    print(
        "Verified 431 prepared starts, sample bookkeeping, grouped endpoints,",
        len(traces),
        "period traces and",
        len(witnesses),
        "projected read strips.",
    )
    for group in ["positive", "suffix_flip", "shortest_alternative", "arm"]:
        members = [
            r for r in table if (r["arm"] if group == "arm" else r["panel"] == group)
        ]
        print(
            group,
            len(members),
            Counter(r["status_1e9"] for r in members),
            Counter(r["status_1e10"] for r in members) if group != "arm" else "",
        )


if __name__ == "__main__":
    main()
