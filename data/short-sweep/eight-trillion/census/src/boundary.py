"""Retrospective comparison only. Re-enumerate every primitive starting word."""

from itertools import product
from collections import Counter, defaultdict
from crossing import ROOT, DERIVED, read, save, mirror
import math, sys

where = ROOT / "comparison"


def unique(rows, key):
    d = {q[key]: q for q in rows}
    assert len(d) == len(rows)
    return d


def dist(w):
    indices = [i for i, c in enumerate(w) if w.count(c) == 2]
    i, j = indices
    return min(j - i, len(w) + i - j)


def enumerate_cases():
    literal = {}
    duplicates = []
    for n in range(5, 13):
        for rest in product("LR", repeat=n - 1):
            w = "L" + "".join(rest)
            if min(w.count("L"), w.count("R")) != 2:
                continue
            g = dist(w)
            assert g == dist(w[::-1]) == dist(mirror(w))
            divisor = next(
                (k for k in range(1, n) if n % k == 0 and w == w[:k] * (n // k)), None
            )
            assert bool(divisor) == (2 * g == n)
            if divisor:
                assert divisor == n // 2
                duplicates.append(dict(n=n, g=g, word=w, primitive=w[:divisor]))
                continue
            rotations = [p[i:] + p[:i] for p in [w, mirror(w)] for i in range(n)]
            assert len(set(rotations)) == 2 * n
            literal[w] = (n, g, min(rotations))
    phases = {}
    for n in range(5, 13):
        for g in range(1, (n + 1) // 2):
            f = "L" * (n - g - 1) + "R" + "L" * (g - 1) + "R"
            for k in range(n):
                t = f[k:] + f[:k]
                w = t if t[0] == "L" else mirror(t)
                assert w not in phases and literal[w] == (n, g, f)
                phases[w] = (n, g, f, k, int(t[0] == "R"))
    assert (
        literal.keys() == phases.keys()
        and len(literal) == 258
        and len(duplicates) == 18
    )
    return phases, duplicates


def old_measurements():
    prior = unique(read(where / "short-sides.csv"), "word")
    archived = unique(read(where / "tim-classes.csv"), "rule")
    assert len(prior) == len(archived) == 116
    sizes = {}
    groups = {}
    for w, q in prior.items():
        r = archived[mirror(w)]
        a = [int(q["side" + str(j)]) for j in range(8, 12)]
        assert [int(r["side_1e10"]), int(r["side_1e11"])] == a[-2:]
        assert r["cls"] == q["status"] == kind(*a[-2:])
        sizes[w] = a
        groups[w] = "702"
    repaired = defaultdict(dict)
    for q in read(where / "repairs.csv"):
        w = q["word"]
        assert w not in prior
        repaired[w][int(q["t"])] = max(int(q["width"]), int(q["height"]))
    assert len(repaired) == 3
    for w, r in repaired.items():
        sizes[w] = [r[10**i] for i in range(8, 12)]
        groups[w] = "repair"
    matched = 0
    lower = {}
    for q in read(where / "short-checks.csv"):
        w = q["rule"]
        u = int(q["moves"])
        side = max(int(q["width"]), int(q["height"]))
        if w in sizes:
            assert u in (10**10, 10**11)
            assert sizes[w][-2 if u == 10**10 else -1] == side
            matched += 1
        else:
            assert w == "LRLRRR"
            lower[u] = side
    assert matched == 116 and lower == {10**10: 3377, 20647503732: 80538}
    print(
        "Raw Tim labels",
        len(prior),
        "short-sweep checkpoints",
        matched,
        "repaired escapes",
        len(repaired),
    )
    return sizes, groups


def kind(a, b):
    return "slow" if b**5 < 10 * a**5 else "growing"


def comparison():
    phases, discarded = enumerate_cases()
    sizes, sources = old_measurements()
    earlier = unique(read(where / "short-ledger.csv"), "rule")
    newer = unique(read(DERIVED / "census.csv"), "rule")
    after = unique(read(where / "after-100B.csv"), "rule")
    cycles = unique(read(where / "short-sides.csv"), "word")
    assert set(phases) == set(earlier) | set(newer)
    assert set(earlier).isdisjoint(newer)
    out = []
    for w, (n, g, f, k, ref) in phases.items():
        a = [""] * 4
        if w in earlier:
            assert n < 11 and int(earlier[w]["length"]) == n
            z = earlier[w]
            status = z["status"]
            source = sources.get(w, "incomplete" if status == "finite" else "none")
            if w in sizes:
                a = sizes[w]
                if w in cycles:
                    assert cycles[w]["cycle"] == f
            if z["period"] and w in sizes:
                assert (
                    int(after[w]["moves"]) > 10**11
                    and after[w]["highway_period_east_north"].split()[0] == z["period"]
                )
        else:
            z = newer[w]
            assert n >= 11 and (
                int(z["length"]),
                int(z["minority_gap"]),
                z["family"],
                int(z["K"]),
                int(z["reflected"]),
            ) == (n, g, f, k, ref)
            status = z["ledger_status"]
            source = "138" if z["source"] == "earlier" else "new"
            if z["label"] != "highway":
                a = [int(z["side" + str(i)]) for i in range(8, 12)]
                assert kind(*a[-2:]) == z["label"]
        assert (
            status != "finite" or a[-1] or w == "LRLRRR" or z.get("label") == "highway"
        )
        if w == "LRLRRR":
            a[-2] = 3377
        predicted = "slow" if n >= 4 * g - 1 else "growing"
        observed = kind(a[-2], a[-1]) if a[-1] else ""
        category = "supported" if z["period"] else status
        assert category in ("finite", "excluded", "supported")
        out.append(
            dict(
                length=n,
                gap=g,
                family=f,
                K=k,
                reflected=ref,
                rule=w,
                tim=mirror(w),
                source=source,
                ledger=category,
                period=z["period"],
                exclusion=z["exclusion"],
                side8=a[0],
                side9=a[1],
                side10=a[2],
                side11=a[3],
                prediction=predicted,
                observed=observed,
                off=int(predicted != observed) if observed else "",
            )
        )
    return out, discarded


def count(name, rows):
    direct = [q for q in rows if q["observed"]]
    mistakes = [q for q in direct if q["off"]]
    return dict(
        group=name,
        starts=len(rows),
        finite=sum(r["ledger"] == "finite" for r in rows),
        excluded=sum(r["ledger"] == "excluded" for r in rows),
        supported=sum(r["ledger"] == "supported" for r in rows),
        without_pair=len(rows) - len(direct),
        observed=len(direct),
        slow=sum(r["observed"] == "slow" for r in direct),
        growing=sum(r["observed"] == "growing" for r in direct),
        mistakes=len(mistakes),
        cycles=len({r["family"] for r in direct}),
        affected_cycles=len({r["family"] for r in mistakes}),
        mistakes_015=sum(
            (r["prediction"] == "slow")
            != (math.log10(r["side11"] / r["side10"]) < 0.15)
            for r in direct
        ),
        mistakes_0225=sum(
            (r["prediction"] == "slow")
            != (math.log10(r["side11"] / r["side10"]) < 0.225)
            for r in direct
        ),
        mistakes_1B=sum(
            r["prediction"] != kind(r["side8"], r["side9"]) for r in direct
        ),
        mistakes_10B=sum(
            r["prediction"] != kind(r["side9"], r["side10"]) for r in direct
        ),
    )


def main(check):
    audit, discarded = comparison()
    counts = []
    for mode, rows in [
        ("all", audit),
        ("short", [q for q in audit if q["length"] <= 10]),
        ("long", [q for q in audit if q["length"] >= 11]),
    ]:
        for group, rs in [
            ("all", rows),
            ("finite", [r for r in rows if r["ledger"] == "finite"]),
            ("excluded", [r for r in rows if r["ledger"] == "excluded"]),
            ("supported", [r for r in rows if r["ledger"] == "supported"]),
        ]:
            result = count(mode + "_" + group, rs)
            counts.append(result)
            if mode == "all":
                print("Comparison", result)
    for status in ["702", "repair", "138", "new"]:
        counts.append(
            count(
                "finite_" + status,
                [q for q in audit if q["source"] == status and q["ledger"] == "finite"],
            )
        )
    for ref in [0, 1]:
        counts.append(
            count(
                f"finite_reflected_{ref}",
                [q for q in audit if q["ledger"] == "finite" and q["reflected"] == ref],
            )
        )
    groups = defaultdict(list)
    for q in audit:
        groups[q["length"], q["gap"]].append(q)
    grid = []
    for (n, g), rows in groups.items():
        data = count(rows[0]["family"], rows)
        keep = [r for r in rows if r["ledger"] == "finite" and r["observed"]]
        grid.append(
            dict(
                n=n,
                gap=g,
                **data,
                finite_pairs=len(keep),
                finite_slow=sum(q["observed"] == "slow" for q in keep),
                finite_mistakes=sum(q["off"] for q in keep),
            )
        )
    for fn, rows in [
        ("all-starts", audit),
        ("duplicates", discarded),
        ("by-selection", counts),
        ("by-cycle", grid),
    ]:
        save(where / (fn + ".csv"), rows, check)


if __name__ == "__main__":
    main("--check" in sys.argv)
