"""Check the two prospective side calls against full home boards.
The explanation uses post-outcome evidence, never the predictor inputs."""

from review28 import numeric, ident, verify
from score28 import *
from arcs28 import poses
from eight29 import decision
from waits import chain, home, colour


def frozen(path):
    with path.open("rb") as f:
        while line := f.readline():
            info = json.loads(line)
            d = f.read(20064)
            need(len(d) == 20064 and max(d) < 10)
            yield info, d


def extract(prior):
    base = LOCK / "last"
    base.mkdir(exist_ok=True)
    reset = {ident(r) for r in read(prior / "separations.csv")}
    for k in ["windows", "waits"]:
        dump(base, k, [r for r in read(prior / (k + ".csv")) if ident(r) in reset])
    with (base / "frozen.bin").open("wb") as f:
        for r, d in frozen(prior / "frozen.bin"):
            if ident(r) in reset:
                f.write(json.dumps(r, sort_keys=True).encode() + b"\n" + d)
    need(len(reset) == 22)


def dump(folder, k, rows):
    if not rows:
        return
    path = folder / (k + ".csv")
    if "--check" in sys.argv:
        verify(rows, path)
        return
    with path.open("w") as f:
        w = csv.DictWriter(f, fieldnames=rows[0], lineterminator="\n")
        w.writeheader()
        w.writerows(rows)


def tasks(folder, old=False, control=False):
    win = {ident(r): numeric(r) for r in read(folder / "windows.csv")}
    waits0 = {ident(r): numeric(r) for r in read(folder / "waits.csv")}
    stages = defaultdict(dict)
    for path in ["frozen.bin"] if old else ["frozen.bin", "changed.bin"]:
        for info, d in frozen(folder / path):
            tag = info["stage"]
            need(tag not in stages[ident(info)])
            stages[ident(info)][tag] = (info, d)
    for k, r in waits0.items():
        if control and not r["start_together"]:
            v = r | dict(elapsed=0, reset_at=r["clock"], paired_to_reset=0)
            yield v, win[k], stages[k] | dict(S=stages[k]["O"]), False
        elif not control and r["reset"]:
            yield r, win[k], stages[k], old
        elif not r["reset"]:
            need(set(stages[k]) in ({"O"}, {"O","C"}))


def rings(d, p, q):
    return (chain.ring(d, p), chain.ring(d, q))


def mask(c):
    return int(chain.HOME in c[0]) + 2 * int(chain.HOME in c[1])


def which(x):
    return {1: 1, 2: -1, 0: 0, 3: 0}[x]


def cost(y, v):
    if not y or not v:
        return ""
    return max(y / v, v / y)


def unpack(buf):
    return struct.unpack_from("<Q", buf)[0], bytearray(buf[8:])


def first_trace(d, p, q, t, base):
    # Track target/home membership after every physical switch.
    # A change outside the current two circuits leaves them invariant.
    a = d.copy()
    b = d.copy()
    tr = home(b)
    c = rings(a, p, q)
    rows = []
    current = mask(c)
    hot = {u[:2] for route in c for u in route}
    for j, (x, y, h, v) in enumerate(tr):
        need(a[ix(x, y)] == v)
        a[ix(x, y)] = (v + 1) % 10
        if v not in (0, 4) or (x, y) not in hot:
            continue
        after = rings(a, p, q)
        nextmask = mask(after)
        rows.append(
            base
            | dict(
                t=t + j,
                offset=j,
                x=x,
                y=y,
                h=h,
                read=v,
                before=current,
                after=nextmask,
                oldP=len(c[0]),
                oldQ=len(c[1]),
                P=len(after[0]),
                Q=len(after[1]),
                joined=int(p in after[1]),
                on_P=int(any(z[:2] == (x, y) for z in c[0])),
                on_Q=int(any(z[:2] == (x, y) for z in c[1])),
            )
        )
        c = after
        current = nextmask
        hot = {u[:2] for route in c for u in route}
    need(a == b and c == rings(b, p, q))
    return rows


def analyse(job):
    r, w, frames, old = job
    g, i = ident(r)
    x, y, k = key(r)
    dx, dy = D[k]
    p, q = poses(r)
    a, b = ix(x, y), ix(x - dx, y - dy)
    o, d = frames["O"]
    s, f = frames["S"]
    need(s["clock"] == r["reset_at"] and s["rank"] == r["opening"] + r["elapsed"])
    need(all(s[q] == v for q, v in estimate(r, f).items()))
    origin = s["rank"]
    until = w["split"] or w["through"]
    gap = r["gap"] - r["elapsed"]
    total = origin + gap
    winner = r["side"]
    need(f[a] == f[b] and colour(p, f) == colour(q, f) == colour(chain.HOME, f))
    meta, events = waits.worker((i, w, d, a, b, k, until, None))
    need(all(r[key] == v for key, v in meta.items()))
    events = [e for e in events if e["rank"] > origin]
    touched = [e for e in events if e["changes"] or e["mask"]]
    extract = fetch((s["clock"], f, [e["end"] for e in touched])) if touched else {}
    c = rings(f, p, q)
    need(q not in c[0])
    base = dict(group=g, trial=i)
    state = mask(c)
    first = None
    changes = []
    cuts = []
    joint = returns = 0
    previous_rank = origin
    ends = 0
    instant = bool(state)
    for e in touched:
        t, prior = unpack(extract[e["end"]])
        n = e["rank"] - origin
        need(t == e["home"] and e["mask"] == state and c == rings(prior, p, q))
        if state:
            need(e["rank"] == previous_rank + 1)
        previous_rank = e["rank"]
        post = prior.copy()
        path = home(post)
        m = int(p in [v[:3] for v in path]) + 2 * int(q in [v[:3] for v in path])
        need(t + len(path) == e["end"] and state == m)
        h = rings(post, p, q)
        change = int(h[0] != c[0]) + 2 * int(h[1] != c[1])
        endmask = mask(h)
        need(endmask == e["next_mask"] and (q in h[0]) == e["next_together"])
        is_split = m in (1, 2)
        if is_split:
            need(
                n == gap
                and r["complete"]
                and which(m) == winner
                and (n - joint) % 2 == 1
            )
        else:
            need(post[a] == post[b])
        if change or m:
            changes.append(
                base
                | dict(
                    trip=n,
                    home=t,
                    end=e["end"],
                    before=m,
                    after=endmask,
                    changed=change,
                    oldP=len(c[0]),
                    oldQ=len(c[1]),
                    P=len(h[0]),
                    Q=len(h[1]),
                    joined=int(q in h[0]),
                    switches=e["changes"],
                    solo=int(is_split),
                )
            )
        if change and not m:
            need((n - joint) % 2 == 0, "change phase", g, i, n)
            need(colour(p, post) == colour(q, post) == colour(chain.HOME, post))
        if first is None and change:
            first = (n, change, t, prior, post, endmask, is_split, e["end"])
            if not is_split:
                need(not m and n % 2 == 0)
                cuts = first_trace(prior, p, q, t, base)
                need(cuts and cuts[-1]["after"] == endmask)
                for bit in [1, 2]:
                    if change & bit:
                        need(any(v["after"] & bit for v in cuts))
        if not is_split:
            joint += int(m == 3)
            returns += int(q not in c[0] and q in h[0])
        c, state = h, endmask
    need(joint == r["both"] - r["paired_to_reset"])
    if instant:
        need(gap <= 1 and (not gap or winner))
    if not old:
        need(("C" in frames) == bool(first and not first[6]), g, i, "pause C")
    call = s["call"]
    pred = s["estimate"]
    rec = base | dict(
        strict=r["strict"],
        x=x,
        y=y,
        rotation=k,
        reset=s["clock"],
        forecast=call,
        solo=winner,
        complete=r["complete"],
        wait=gap,
        instant=int(instant),
        reunions=returns,
        paired=joint,
        estimate=pred,
    )
    early = first is not None and not first[6]
    fc = first[1] if first else 0
    ch = which(fc)
    rec.update(
        first=first[0] if first else "",
        first_clock=first[7] if first else "",
        change_mask=fc,
        first_side=ch,
        pre_split=int(early),
        after_mask=first[5] if first else "",
        change_correct=int(ch == call) if ch and call else "",
        solo_correct=int(winner == call) if winner and call else "",
    )
    result = {}
    if early:
        n, _, t, prior, post, fmask, _, end = first
        result = estimate(r, post)
        if not old:
            z, raw = frames["C"]
            need(
                z["clock"] == end
                and z["rank"] == n + origin
                and z["changed"] == fc
                and post == raw
            )
            need(all(z[k] == v for k, v in result.items()))
        if ch:
            need(not result["shared"] and fmask in (0, fc))
            if fmask and n < gap:
                need(n + 1 == gap and winner == ch)
            if not fmask and winner:
                need(gap - n >= 3)
        if fmask in (1, 2) and n < gap:
            need(n + 1 == gap and winner == which(fmask))
    amended = call
    length = 0
    if early:
        Ppath, Qpath = rings(post, p, q)
        amended = decision(call, fc, Ppath, Qpath)
        if ch:
            length = len(Ppath if ch == 1 else Qpath)
    rec.update(
        changed_length=length,
        used_eight=int(amended != call),
        eight_call=amended,
        eight_correct=int(amended == winner) if amended and winner else "",
    )
    left = gap - first[0] if early else None
    v = result.get("estimate")
    z = result.get("call")
    ok = bool(early and winner and pred and v)
    fixed = cost(left, pred) if ok else ""
    revised = cost(left, v) if ok else ""
    rec.update(
        rejoined=result.get("shared", ""),
        remaining=left if early else "",
        new_estimate=v if v else "",
        new_call=z if early else "",
        new_correct=int(z == winner) if z and winner else "",
        old_error=fixed,
        new_error=revised,
        better=int(revised < fixed) - int(revised > fixed) if ok else "",
    )
    return rec, changes, cuts, bytes(first[3]) if early else b""


def summary(rows, old):
    def calc(name, x):
        paired = [r for r in x if r["better"] != ""]
        same = [r for r in x if r["new_correct"] != "" and r["solo_correct"] != ""]
        direct = [r for r in x if r["pre_split"] and r["first_side"] and r["solo"]]

        def med(k):
            return median(a[k] for a in paired) if paired else ""

        def eligible(k):
            return [a[k] for a in x if a[k] != ""]

        return dict(
            sample=name,
            n=len(x),
            solo=sum(bool(r["solo"]) for r in x),
            instant=sum(r["instant"] for r in x),
            changes=sum(r["pre_split"] for r in x),
            missed=sum(not r["change_mask"] for r in x),
            simultaneous=sum(r["change_mask"] == 3 for r in x),
            on_split=sum(bool(r["change_mask"]) and not r["pre_split"] for r in x),
            change_calls=len(eligible("change_correct")),
            change_correct=sum(eligible("change_correct")),
            solo_calls=len(eligible("solo_correct")),
            solo_correct=sum(eligible("solo_correct")),
            decisive=len(direct),
            first_won=sum(r["first_side"] == r["solo"] for r in direct),
            failed_links=sum(r["pre_split"] and r["after_mask"] == 0 for r in x),
            immediate_solo_links=sum(
                r["pre_split"] and r["after_mask"] in (1, 2) for r in x
            ),
            reunions=sum(bool(r["reunions"]) for r in x),
            common_calls=len(same),
            old_correct=sum(a["solo_correct"] for a in same),
            new_correct=sum(a["new_correct"] for a in same),
            eight_eligible=sum(r["used_eight"] for r in x),
            eight_unfinished=sum(r["used_eight"] and not r["solo"] for r in x),
            repairs=sum(r["used_eight"] and r["solo_correct"] == 0 for r in x),
            cost=sum(r["used_eight"] and r["solo_correct"] == 1 for r in x),
            scored=len(paired),
            better=sum(a["better"] == 1 for a in paired),
            worse=sum(a["better"] == -1 for a in paired),
            fixed=med("old_error"),
            updated=med("new_error"),
        )

    return (
        [calc("prior", rows)]
        if old
        else [
            calc("primary", [r for r in rows if r["group"] == "main" and r["strict"]]),
            calc("all", [r for r in rows if r["group"] == "main"]),
            calc("extra", [r for r in rows if r["group"] == "extra"]),
        ]
    )


def report(folder, old=False, control=False):
    prefix = "control-" if control else ""
    todo = list(tasks(folder, old, control))
    if not todo:
        print("No separations")
        if "--check" in sys.argv:
            need(not read(folder/(prefix+"race.csv")) and not (folder/(prefix+"first.bin")).read_bytes())
        else:
            (folder/(prefix+"race.csv")).write_bytes(Path("report/reference/headers/race.csv").read_bytes())
            (folder/(prefix+"first.bin")).write_bytes(b"")
        return
    with ThreadPoolExecutor(max_workers=2) as pool:
        results = list(pool.map(analyse, todo))
    rows = [z[0] for z in results]
    dump(folder, prefix + "race", rows)
    dump(folder, prefix + "stats", summary(rows, old))
    dump(folder, prefix + "changes", [v for z in results for v in z[1]])
    dump(folder, prefix + "first-trace", [v for z in results for v in z[2]])
    path = folder / (prefix + "first.bin")
    raw = b"".join(z[3] for z in results)
    if "--check" in sys.argv:
        need(path.read_bytes() == raw)
    else:
        path.write_bytes(raw)
    print(
        len(results),
        "separations",
        Counter(r["change_mask"] for r in rows),
        Counter(r["after_mask"] for r in rows),
    )
    for r in rows:
        if r["solo_correct"] == 0:
            print(
                "side miss",
                r["trial"],
                r["first"],
                r["wait"],
                r["new_call"],
                r["new_estimate"],
            )


if __name__ == "__main__":
    if "--extract" in sys.argv:
        extract(Path(sys.argv[-1]))
    old = "--prior" in sys.argv
    report(
        LOCK / "last" if old else Path("work/preview") if "--live" in sys.argv else P,
        old,
        "--control" in sys.argv,
    )
