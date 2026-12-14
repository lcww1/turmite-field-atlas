"""Secondary panel with identical classifiers and forecast score, separate eligibility."""

import datetime, hashlib, subprocess, sys, math
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
from statistics import fmean
from crossing import ROOT, DATA, FIT, END, events, classify, read, save, mirror
from observe import projected, wait_record

EXTRA = ROOT / "replication"


def eligible():
    pool = [
        q
        for q in read(DATA / "two-minority-turns.csv")
        if not int(q["in_138"]) and q["rule"].startswith("LRR")
    ]
    assert len(pool) == 10
    records = {}
    for q in pool:
        w = q["rule"]
        s = next(r for r in read(DATA / "new_stops.csv") if r["word"] == w)
        rows = [r for r in read(DATA / "new_samples.csv") if r["word"] == w]
        side = {int(r["t"]): max(int(r["width"]), int(r["height"])) for r in rows}
        lab = (
            "highway"
            if s["status"] == "highway"
            else ("slow" if math.log10(side[END] / side[FIT]) < 0.2 else "growing")
        )
        records[w] = dict(
            rule=w,
            family=q["family"],
            K=q["K"],
            side10=side.get(FIT, ""),
            side100=side.get(END, ""),
            status=lab,
            include=int(lab == "slow"),
        )
    return records


def predictions(folder):
    accepted = eligible()
    monitored = {(q["word"], int(q["t"])): q for q in read(DATA / "new_samples.csv")}
    locked = []
    earlier = []
    for w, q in accepted.items():
        if not q["include"]:
            continue
        rows, ledger, state = events(folder, w, FIT)
        for t, s in state.items():
            r = monitored[w, t]
            assert s == tuple(
                int(r[k]) for k in ("area", "width", "height", "x", "y", "heading")
            )
        pairs = classify(w, rows, ledger)
        earlier.extend(pairs)
        matched = [r for r in pairs if r["joint"]]
        last = matched[-1] if matched else {}
        locked.append(
            dict(
                rule=w,
                tim=mirror(w),
                family=q["family"],
                side10=max(rows),
                arrivals=len(pairs),
                complete=sum(bool(r["gap"]) for r in pairs),
                matches=len(matched),
                links=sum(r["linked"] for r in pairs),
                longest=max([r["streak"] for r in pairs] + [0]),
                last_side=last.get("side", ""),
                last_streak=last.get("streak", ""),
                inset=last.get("inset", ""),
            )
        )
    return locked, earlier


def dispatch(work, exe):
    accepted = eligible()
    save(EXTRA / "eligible.csv", list(accepted.values()))
    words = [w for w, r in accepted.items() if r["include"]]
    print("Secondary rules", words, flush=True)
    train = work / "training"
    test = work / "testing"
    train.mkdir(exist_ok=True, parents=True)
    test.mkdir(exist_ok=True)

    def run_early(w):
        if (train / (w + ".done")).exists():
            return
        subprocess.run([exe / "first", w, train], check=True)
        (train / (w + ".done")).touch()

    with ThreadPoolExecutor(2) as pool:
        list(pool.map(run_early, words))
    lock = EXTRA / "predictions.csv"
    locked, _ = predictions(train)
    if not lock.exists():
        save(lock, locked)
        fs = (
            [lock]
            + sorted(train.glob("*.events"))
            + sorted(train.glob("*.checks"))
            + sorted(train.glob("*.ledger"))
        )
        assert len(fs) == 3 * len(words) + 1
        (EXTRA / "prediction-inputs.sha256").write_text(
            "".join(
                hashlib.sha256(p.read_bytes()).hexdigest() + "  " + p.name + "\n"
                for p in fs
            )
        )
        (EXTRA / "prediction.utc").write_text(
            datetime.datetime.now(datetime.timezone.utc).isoformat() + "\n"
        )
    save(lock, locked, True)
    print(
        "Secondary insets frozen",
        (EXTRA / "prediction.utc").read_text().strip(),
        locked,
        flush=True,
    )
    for line in (EXTRA / "prediction-inputs.sha256").read_text().splitlines():
        h, n = line.split("  ", 1)
        p = lock if n == "predictions.csv" else train / n
        assert hashlib.sha256(p.read_bytes()).hexdigest() == h

    def run_late(group):
        if all((test / (r["rule"] + ".done")).exists() for r in group):
            return
        args = [exe / "cross", test, str(END)]
        for r in group:
            args.extend([r["rule"], str(r["inset"] or 0)])
        subprocess.run(args, check=True)
        for r in group:
            (test / (r["rule"] + ".done")).touch()

    # Allocate balanced groups of at most three words.
    blocks = max(2, (len(locked) + 2) // 3)
    with ThreadPoolExecutor(2) as pool:
        list(
            pool.map(
                run_late, [locked[k::blocks] for k in range(min(blocks, len(locked)))]
            )
        )
    print("Secondary complete", flush=True)


def table(train, test, check=False):
    save(EXTRA / "eligible.csv", list(eligible().values()), True)
    locked, early = predictions(train)
    save(EXTRA / "predictions.csv", locked, True)
    monitored = {(q["word"], int(q["t"])): q for q in read(DATA / "new_samples.csv")}
    allrows = []
    waiting = []
    scores = []
    late_tests = []
    for plan in locked:
        w = plan["rule"]
        d = plan["inset"]
        old, _, early_state = events(train, w, FIT)
        rows, _, late_state = events(test, w, END)
        for t, s in late_state.items():
            r = monitored[w, t]
            assert s == tuple(
                int(r[k]) for k in ("area", "width", "height", "x", "y", "heading")
            )
            if t <= FIT:
                assert early_state[t] == s
        for j, a in old.items():
            b = rows[j]
            assert all(
                getattr(a, k) == getattr(b, k)
                for k in ("x", "y", "h", "l", "r", "b", "u", "s", "t", "area", "pre2")
            ) and b.trace.startswith(a.trace)
        pairs = classify(w, rows)
        allrows.extend(pairs)
        for p in early:
            if p["rule"] == w and p["gap"]:
                assert p == next(q for q in pairs if q["side"] == p["side"])
        waiting.extend([wait_record(w, old, FIT), wait_record(w, rows, END)])
        late = [p for p in pairs if p["start"] > FIT]
        values = []
        for p in late:
            test_row = projected(w, rows, p, d) if d else {}
            if not d:
                assert not rows[p["side"]].projected and not rows[p["side"]].changes
            if test_row.get("hit", "") != "":
                values.append(test_row["hit"])
            late_tests.append(
                dict(
                    rule=w,
                    family=plan["family"],
                    side=p["side"],
                    start=p["start"],
                    gap=p["gap"],
                    observed_match=p["joint"],
                    **test_row,
                )
            )
        cont = 0
        prev = plan["last_side"]
        if prev:
            for q in late:
                if q["side"] == prev + 2 and q["linked"] and q["inset"] == d:
                    cont += 1
                    prev += 2
                else:
                    break
        scores.append(
            dict(
                **plan,
                side100=max(rows),
                late_odd=len(late),
                late_complete=sum(bool(q["gap"]) for q in late),
                open_crossings=sum(not bool(q["gap"]) for q in late),
                open_wait=int(max(rows) % 2 == 0),
                spanning=sum(
                    q["start"] <= FIT and q["gap"] != "" and q["start"] + q["gap"] > FIT
                    for q in pairs
                ),
                late_any=sum(q["joint"] for q in late),
                late_links=sum(q["linked"] for q in late),
                overall_streak=max([q["streak"] for q in pairs] + [0]),
                eligible=len(values),
                hits=sum(values),
                rate=format(fmean(values), ".8f") if values else "",
                continued=cont if d else "",
            )
        )
    fam = []
    for f in sorted({r["family"] for r in scores}):
        selected = [r for r in scores if r["family"] == f]
        rates = [r["hits"] / r["eligible"] for r in selected if r["eligible"]]
        fam.append(
            dict(
                family=f,
                rules=len(selected),
                with_d=sum(bool(r["inset"]) for r in selected),
                scored_rules=len(rates),
                scored=sum(r["eligible"] for r in selected),
                hits=sum(r["hits"] for r in selected),
                mean_rule_rate=format(fmean(rates), ".8f") if rates else "",
            )
        )
    for q in late_tests:
        for k in "forecast_d predicted pose within_box entry_shift field incorrect_colours first_wrong_colour writes wrong_departure_counts first_wrong_count wait_writes corner_writes upper_writes penultimate duration arrival ordered raw hit".split():
            q.setdefault(k, "")
    for n, ls in [
        ("rules", scores),
        ("families", fam),
        ("early-crossings", early),
        ("crossings", allrows),
        ("censored", waiting),
        ("later-tests", late_tests),
    ]:
        if ls:
            save(EXTRA / (n + ".csv"), ls, check)
    print(
        "Replication",
        len(scores),
        "starts",
        len(fam),
        "families",
        sum(bool(r["inset"]) for r in scores),
        "with forecasts",
        sum(r["hits"] for r in scores),
        "of",
        sum(r["eligible"] for r in scores),
        "predictions matched",
    )


if __name__ == "__main__":
    if sys.argv[1:2] == ["--run"]:
        dispatch(Path(sys.argv[2]).resolve(), Path(sys.argv[3]).resolve())
    else:
        table(EXTRA / "early", EXTRA / "late", "--check" in sys.argv)
