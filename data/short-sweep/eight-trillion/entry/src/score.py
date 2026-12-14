"""Frozen parent comparison and sensitivity checks, with no post-landmark predictors."""

from collections import Counter, defaultdict
from random import Random
from statistics import fmean
from compare import rows, save

MODES = ("primary", "competing_as_negative", "blocked_and_missing")


def combine(landmark, follow):
    index = {r["id"]: r for r in follow}
    assert set(index) == {r["id"] for r in landmark if r["stop"] == "budget"}
    out = []
    for q in landmark:
        r = index.get(q["id"], q)
        assert q["word"] == r["word"]
        status = r["status"]
        if r["stop"] == "highway":
            destination = ("prior_" if int(r["path"]) <= 10**9 else "later_") + status
        elif r["stop"] == "resource":
            destination = "resource"
        else:
            assert int(r["clock"]) == 10**10
            destination = "finite"
        out.append(
            {
                **{
                    k: q[k]
                    for k in ("id", "parent", "suffix", "word", "number", "full_check")
                },
                "landmark_status": q["status"],
                "landmark_match": q["match"],
                "landmark_edits": q["edits"],
                "score_status": q["score_status"],
                "unfinished_at_landmark": q["open_unique"],
                "landmark_failure": q["failed_move"],
                "landmark_events": q["events"],
                "outcome": destination,
                "terminal_clock": r["clock"],
                **{
                    k: r[k]
                    for k in (
                        "period",
                        "dx",
                        "dy",
                        "path",
                        "pose",
                        "full",
                        "target_phase",
                        "turn_mirror",
                    )
                },
            }
        )
    assert len(out) == 384
    return out


def paired(q, mode):
    groups = defaultdict(list)
    for row in q:
        groups[int(row["parent"])].append(row)
    assert set(groups) == set(range(1, 49))
    result = []
    for j in sorted(groups):
        group = groups[j]
        assert len(group) == 8
        out = Counter(q["outcome"] for q in group)
        positive = []
        negative = []
        for x in group:
            if mode != "blocked_and_missing" and x["score_status"] != "finite":
                continue
            score = (
                float("-inf")
                if x["score_status"] != "finite"
                else -int(x["landmark_edits"]),
                int(x["landmark_match"]),
            )
            if x["outcome"] == "later_target":
                positive.append(score)
            if x["outcome"] == "finite" or (
                mode == "competing_as_negative"
                and x["outcome"] in ("later_other", "later_drawing")
            ):
                negative.append(score)
        pairs = len(positive) * len(negative)

        def win(i):
            return sum(
                int(a[i] > b[i]) + int(a[i] >= b[i]) for a in positive for b in negative
            )

        y, z = win(0), win(1)
        result.append(
            dict(
                mode=mode,
                parent=j,
                prior=sum(v for k, v in out.items() if k.startswith("prior_")),
                target=out["later_target"],
                finite=out["finite"],
                competing=out["later_drawing"] + out["later_other"],
                resource=out["resource"],
                cases=len(positive),
                negatives=len(negative),
                pairs=pairs,
                edit_wins=y / 2,
                length_wins=z / 2,
                difference=(y - z) / (2 * pairs) if pairs else "",
            )
        )
    return result


def measure(rows):
    return (
        sum(x["pairs"] for x in rows),
        sum(x["edit_wins"] for x in rows),
        sum(x["length_wins"] for x in rows),
    )


def pct(data, q):
    if not data:
        return ""
    a = (len(data) - 1) * q
    i = int(a)
    return data[i] + (a - i) * (data[min(i + 1, len(data) - 1)] - data[i])


def evaluate(parents):
    n, e, l = measure(parents)
    hits = [q for q in parents if q["pairs"] > 0]
    cases = sum(q["cases"] for q in hits)
    rng = Random(27220261213)
    draws = []
    values = [(q["pairs"], q["edit_wins"] - q["length_wins"]) for q in parents]
    for _ in range(20000):
        a = 0
        b = 0.0
        for i in range(48):
            t, d = values[rng.randrange(48)]
            a += t
            b += d
        if a:
            draws.append(b / a)
    draws.sort()
    lo, hi = pct(draws, 0.025), pct(draws, 0.975)
    errors = []
    if cases < 16:
        errors.append("fewer than 16 paired cases")
    if len(hits) < 12:
        errors.append("fewer than 12 informative parents")
    if not draws:
        errors.append("undefined interval")
    elif hi - lo > 0.30:
        errors.append("interval wider than 0.30")
    if draws and lo <= 0 <= hi:
        errors.append("interval spans zero")
    if sum(q["resource"] for q in parents):
        errors.append("unresolved resource stops")
    reason = " | ".join(errors)
    verdict = "inconclusive" if errors else "edits" if lo > 0 else "length"
    omitted = []
    for g in hits:
        m = n - g["pairs"]
        if m:
            omitted.append((e - l - g["edit_wins"] + g["length_wins"]) / m)
    total_cases = sum(q["target"] for q in parents)
    equalE = fmean(q["edit_wins"] / q["pairs"] for q in hits) if hits else ""
    equalL = fmean(q["length_wins"] / q["pairs"] for q in hits) if hits else ""
    record = dict(
        mode=parents[0]["mode"],
        later_targets=total_cases,
        paired_cases=cases,
        informative_parents=len(hits),
        pairs=n,
        edit_wins=e,
        length_wins=l,
        edit_concordance=e / n if n else "",
        length_concordance=l / n if n else "",
        difference=(e - l) / n if n else "",
        equal_parent_edit=equalE,
        equal_parent_length=equalL,
        equal_parent_difference=equalE - equalL if hits else "",
        omit_min=min(omitted, default=""),
        omit_max=max(omitted, default=""),
        lower=lo,
        upper=hi,
        undefined_draws=20000 - len(draws),
        verdict=verdict,
        reason=reason,
    )
    return record


def all_tables(landmark, follow):
    outcomes = combine(landmark, follow)
    parents = []
    scores = []
    for m in MODES:
        p = paired(outcomes, m)
        parents += p
        scores.append(evaluate(p))
    return {"outcomes.csv": outcomes, "parents.csv": parents, "score.csv": scores}


if __name__ == "__main__":
    for name, table in all_tables(rows("landmark.csv"), rows("follow.csv")).items():
        save(name, table)
