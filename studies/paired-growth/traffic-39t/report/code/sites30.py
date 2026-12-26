"""Score frozen individual-cell calls. The forecast code is plan30.py."""

from race29 import *
from statistics import mean
from collections import Counter, defaultdict
from predict import price
from itertools import groupby
import plan30
from math import comb

methods = dict(
    visit=["visit", "route_visit", "cheapest", "switch"],
    switch=["switch", "route_switch", "cheapest", "visit"],
)


def point(j):
    return f"({j % 132 - 55},{j // 132 - 76})"


def earlier(src):
    prior = LOCK / "controls"
    prior.mkdir(exist_ok=True)
    keys = {("extra", 231), ("main", 70)}
    for name in ["windows", "waits"]:
        dump(prior, name, [r for r in read(src / (name + ".csv")) if ident(r) in keys])
    with (prior / "frozen.bin").open("wb") as f:
        for r, d in frozen(src / "frozen.bin"):
            if ident(r) in keys:
                f.write(json.dumps(r, sort_keys=True).encode() + b"\n" + d)
    (prior / "changed.bin").write_bytes(b"")
    with (prior / "changed.bin").open("wb") as f:
        rr = [r for r in read(src / "control-race.csv") if r["pre_split"] == "1"]
        raw = (src / "control-first.bin").read_bytes()
        for n, r in enumerate(rr):
            if ident(r) in keys:
                c = bytearray(raw[n * 20064 : (n + 1) * 20064])
                home(c)
                meta = dict(
                    group=r["group"],
                    trial=int(r["trial"]),
                    clock=int(r["first_clock"]),
                    rank=int(r["first"]),
                    stage="C",
                )
                f.write(json.dumps(meta, sort_keys=True).encode() + b"\n" + c)


def endpoints(paths):
    return mask(paths), int(paths[0][0] in paths[1])


def run_site(job):
    cohort, (r, w, frames, old) = job
    prior = cohort == "earlier"
    group, i = ident(r)
    a, b, k = key(r)
    dx, dy = D[k]
    o, initial = frames["O"]
    finish = w["split"] or w["through"]
    _, events = waits.worker(
        (i, w, initial, ix(a, b), ix(a - dx, b - dy), k, finish, None)
    )
    p, q = poses(r)
    cases = []
    scores = []
    changelog = []
    frames_out = []
    reads = []
    ports = []
    for stage in ["C"] if prior else ["S", "C"]:
        if stage not in frames:
            continue
        z, d = frames[stage]
        tag = z["stage"]
        t = z["clock"]
        first, second = rings(d, p, q)
        plan = plan30.plan(set(first), set(second), d, traffic)
        if not prior:
            need(plan == z["access"], group, i, t)
        base = dict(
            cohort=cohort, group=group, trial=i, strict=r["strict"], stage=tag, clock=t
        )
        general = base | dict(
            x=a,
            y=b,
            rotation=k,
            P=len(first),
            Q=len(second),
            reason=plan["reason"],
            through=finish,
            winner=r["side"],
        )
        if plan["reason"] != "open":
            cases.append(general)
            continue
        targets = {v[0]: v for v in plan["sites"]}
        for j, h, side, v, n, flow, g in plan["sites"]:
            ports.append(
                base
                | dict(
                    x=j % 132 - 55,
                    y=j // 132 - 76,
                    h=h,
                    side=side,
                    digit=v,
                    cost=n,
                    traffic=flow,
                    route=g,
                    **{
                        name: plan[name].index(j) + 1
                        for name in (
                            "visit",
                            "switch",
                            "route_visit",
                            "route_switch",
                            "cheapest",
                        )
                    },
                )
            )
        later = [e for e in events if e["home"] >= t]
        contact = later[0] if later else None
        changed = next((e for e in later if e["changes"]), None)
        when = sorted({e["end"] for e in (contact, changed) if e})
        pre = fetch((t, d, when)) if when else {}
        record = general | dict(
            candidates=len(targets),
            visit_guess=point(plan["visit"][0]),
            switch_guess=point(plan["switch"][0]),
        )
        for action, e in [("visit", contact), ("switch", changed)]:
            if not e:
                continue
            h0, f = unpack(pre[e["end"]])
            need(
                h0 == e["home"] and rings(f, p, q) == (first, second) and not e["mask"]
            )
            g = f.copy()
            tr = home(g)
            need(h0 + len(tr) == e["end"])
            hit = next(
                (j, v)
                for j, v in enumerate(tr)
                if ix(*v[:2]) in targets and (action == "visit" or v[3] in (0, 4))
            )
            delta, (x, y, h, v) = hit
            j = ix(x, y)
            _, head, side, digit, cost, flow, dist = targets[j]
            need(head == h)
            if action == "visit":
                need(v == digit)
                reads.append(bytes(f))
                record.update(visit_home=h0, visit_end=e["end"])
            else:
                need(h0 + delta == e["first"] and (digit + cost - 1) % 10 == v)
            record.update(
                {
                    action + "_clock": h0 + delta,
                    action + "_site": point(j),
                    action + "_side": side,
                    action + "_read": v,
                    action + "_trip": e["rank"]
                    - (z["rank"] + (o["rank"] if prior else 0)),
                }
            )
            for model in methods[action]:
                order = plan[model]
                rank = order.index(j) + 1
                pick = order[0]
                scores.append(
                    base
                    | dict(
                        action=action,
                        model=model,
                        n=len(targets),
                        guess=point(pick),
                        actual=point(j),
                        digit=digit,
                        cost=cost,
                        side=side,
                        predicted_side=targets[pick][2],
                        same_side=int(side == targets[pick][2]),
                        hit=int(j == pick),
                        rank=rank,
                        top3=int(rank <= 3),
                        uniform=1 / len(targets),
                    )
                )
            if action != "switch":
                continue
            after = rings(g, p, q)
            m, reunited = endpoints(after)
            need(m == e["next_mask"] and reunited == e["next_together"])
            changes = first_trace(f, p, q, h0, base)
            need(changes and changes[0]["t"] == h0 + delta)
            bit = 1 if side == 1 else 2
            need(changes[0]["after"] & bit)
            next_event = next((u for u in later if u["home"] == e["end"]), None)
            if m and e["end"] < finish:
                need(next_event and next_event["mask"] == m)
            cut = next(
                (u for u in changes if u["before"] & bit and not (u["after"] & bit)),
                None,
            )
            next_solo = which(m) if m in (1, 2) and e["end"] < finish else 0
            if next_solo:
                need(w["split"] == next_event["end"] and next_solo == r["side"])
            record.update(
                close=e["end"],
                after_mask=m,
                reunited=reunited,
                retained=int(bool(m & bit)),
                cut_after=cut["t"] - h0 - delta if cut else "",
                next_observed=int(e["end"] < finish),
                next_solo=next_solo,
                switch_home=h0,
            )
            changelog.extend(changes)
            frames_out.append(bytes(f))
        if tag != "C" and "C" in frames:
            need(changed and changed["end"] == frames["C"][0]["clock"])
        cases.append(record)
    return cases, scores, changelog, frames_out, ports, reads


def summarize(rows):
    groups = defaultdict(list)
    for r in rows:
        if r["cohort"] == "earlier":
            continue
        labels = (
            ["extra"]
            if r["group"] == "extra"
            else ["all"] + (["primary"] if r["strict"] else [])
        )
        for v in labels:
            groups[r["cohort"], v, r["stage"], r["action"], r["model"]].append(r)
    for (cohort, label, tag, act, model), seq in sorted(groups.items()):
        yield dict(
            cohort=cohort,
            sample=label,
            stage=tag,
            action=act,
            model=model,
            n=len(seq),
            hits=sum(r["hit"] for r in seq),
            top3=sum(r["top3"] for r in seq),
            side=sum(r["same_side"] for r in seq),
            median_rank=median(r["rank"] for r in seq),
            chance=round(sum(r["uniform"] for r in seq), 4),
        )


def main():
    dst = Path("work/preview") if "--live" in sys.argv else P
    if "--extract" in sys.argv:
        earlier(Path(sys.argv[-1]))
    todo = [
        (cohort, job)
        for cohort, folder, ctrl in [
            ("earlier", LOCK / "controls", True),
            ("separated", dst, False),
            ("apart", dst, True),
        ]
        for job in tasks(folder, control=ctrl)
    ]
    with ThreadPoolExecutor(max_workers=3) as pool:
        out = list(pool.map(run_site, todo))
    cases, scores, events, fields, candidates, reads = (
        [x for v in out for x in v[i]] for i in range(6)
    )
    keys = dict.fromkeys(k for r in cases for k in r)
    cases = [keys | r for r in cases]
    totals = list(summarize(scores))
    for name, rows in [
        ("site-cases", cases),
        ("site-scores", scores),
        ("site-summary", totals),
        ("site-traces", events),
        ("site-ports", candidates),
    ]:
        dump(dst, name, rows)
    contacts = dst / "site-contact.bin"
    if "--check" in sys.argv:
        need(contacts.read_bytes() == b"".join(reads))
    else:
        contacts.write_bytes(b"".join(reads))
    file = dst / "site-before.bin"
    blob = b"".join(fields)
    if "--check" in sys.argv:
        need(file.read_bytes() == blob)
    else:
        file.write_bytes(blob)
    print(
        "by stage and result",
        Counter((r["cohort"], r["stage"], r["reason"]) for r in cases),
    )
    print(
        "after first switch",
        Counter(
            (r["cohort"], r["stage"], r.get("after_mask"))
            for r in cases
            if r["reason"] == "open"
        ),
    )


if __name__ == "__main__":
    main()
