"""Verify the finite race, misdirected contacts and direct approach histories."""

from broad import *
from race import run, events, initial, future, slot
import csv
from bisect import bisect_right


def first_hits():
    loss, edge = {}, {}
    for line in open("breaches"):
        t, d, i, k, h, c, b, e = map(int, line.split())
        assert 0 <= i < cases[t][5] and t + 43 <= d < cases[t][7]
        if b:
            loss.setdefault(t, (d, i, k, h, c))
        if e:
            edge.setdefault(t, (d, i, k, h, c))
    return loss, edge


def returns():
    contact, home = {}, {}
    for line in open("contacts"):
        op, t, d, k, h, c, a, m, b = line.split()
        t, d, k, h, c, m = map(int, (t, d, k, h, c, m))
        contact.setdefault(t, (d, k, h, c, a, m, b))
        if op == "L":
            assert (k, h) == (0, 0) and t not in home
            home[t] = (d, k, h, c, a, m, b)
    return contact, home


loss, edge = first_hits()
contact, home = returns()
clocks = [a[0] for a in A]
completed = [t for t, a in cases.items() if a[4] == P and a[7] < 10**11]
exactset = set(exact)
assert len(completed) == 91087 and len(exactset) == 1785 and len(stripe) == 1815


def sign(t):
    n, m = cases[t][5], cases[t][10]
    return "loss" if n > m else "gain" if m > n else "flat"


def at_origin(t):
    if t not in home:
        return "unseen"
    d, k, h, c, a, m, b = home[t]
    return "core" if not core(a) else "empty" if not m else "launch"


def position(t, tm):
    j = bisect_right(clocks, tm) - 1
    s, x, y, h, n = A[j]
    return (tm - s) % 42 if s <= tm < s + 42 * n else None


def broad_sample():
    assert {t for t in completed if sign(t) == "loss"} == set(loss)
    assert set(edge) <= set(loss)
    assert all(t in exactset for t in completed if sign(t) == "gain")
    classes = Counter()
    for t in completed:
        if t in loss:
            d, i, k, h, c = loss[t]
            assert k in (0, 8) or i == cases[t][5] - 1
            classes[k, h, c] += 1
        f = follow(t)
        if at_origin(t) == "launch":
            assert f == (home[t][0], home[t][5])
        elif f:
            assert t in home and home[t][0] < f[0]
        if pop(t) in ("gain", "same", "loss"):
            assert f == (cases[t][7] + 39, cases[t][10])
    print("Completed", dict(sorted(Counter(map(sign, completed)).items())))
    print(
        "First incompatible writes",
        sorted(classes.items()),
        "edge event at any time",
        len(edge),
    )
    print("Exceptional last lane 7", [t for t, a in loss.items() if a[2] == 7])
    for trials in (exact, completed):
        wrong = [t for t in trials if pop(t) == "wrong"]
        print(
            "Wrong contacts",
            len(wrong),
            sorted(Counter(at_origin(t) for t in wrong).items()),
            "later success after failed first pose",
            sum(bool(follow(t)) and at_origin(t) != "launch" for t in wrong),
        )
        print(
            "Later launch after empty port",
            sum(pop(t) == "empty" and bool(follow(t)) for t in trials),
        )


# Test independently of whether a launch follows. Each word specifies the
# sequence of turns starting at an observed contact, in the proposed frame.
routes = [
    ("53a", 0, "RRRLRRRLRLLRRLLRRRLLRRRLRRRRRLRRRRLLLRLRRRRLLRRLLRRRL"),
    ("53b", 0, "RRRRRLLRRLLRRRLLRRRLRRRRRLRRRRLLLRLRRRRLLRRLLRRLRRRLL"),
    ("62a", 10, "LLRRRLRLRRLLRRRLLRRRLRRRRRLRRRRLRRLRRRRLRRRRLLRRLLRLRRRRLLRRLR"),
    ("62b", 10, "LLRLRRRRRRRLRLRLRRLLRRRLLRRRLRRRRRLRRRRLRRLLLLRRLLRLRRRRLLRRLR"),
]


def alt(t):
    for name, z, s in routes:
        if z == cases[t][8] and turns(future[t][: len(s)]) == s:
            return name
    return "-"


def race_sample():
    groups = Counter()
    first = Counter()
    first_contact = Counter()
    extra = Counter()
    rolls = Counter()
    crossed = Counter()
    bad = Counter()
    prior = Counter()
    routes_seen = Counter()
    duration = Counter()
    out = []
    last_hurt = []
    pairs = Counter()
    for t in stripe:
        x, y, h, w, p, n, b, r, z, j, m, l = cases[t]
        (
            ready,
            total,
            why,
            stop,
            matched,
            high,
            low,
            gain,
            injury,
            peak,
            continuous,
            lower,
            count,
            done,
        ) = run(t)
        marker = (n, 2) if b == U else (n - 1, 5)
        hits = [d for d, i, k, h1, c in events[t] if (i, k) == marker]
        burns = [
            (d, i, k, h1, c)
            for d, i, k, h1, c in events[t]
            if 0 <= i < n and k in (0, 8) and c == 3
        ]
        predicted = "loss" if burns else "gain" if hits else "flat"
        assert predicted == sign(t)
        if not burns:
            assert len(hits) <= 1
            checks = (
                [(n, k) for k in range(6)]
                if b == U
                else [(n - 1, k) for k in range(5, 9)]
            )
            for check in checks:
                assert [c for time, i, k, h0, c in events[t] if (i, k) == check] == (
                    [1] if hits else []
                )
        if t not in exactset:
            extra[predicted] += 1
            continue
        assert (t in edge) == bool(burns)
        if burns:
            first_burn, i, k, dir, c = burns[0]
            assert burns[0] == edge[t] == loss[t] and first_burn == injury
            local = [
                (d, h1, c1) for d, i1, k1, h1, c1 in events[t] if (i, k) == (i1, k1)
            ]
            earlier = [a for a in local if a[0] < injury]
            assert len(earlier) <= 1
            if earlier:
                d, h1, c1 = earlier[0]
                assert c1 == 2 and dir == h1
                duration[first_burn - d] += 1
                pairs[position(t, d), position(t, first_burn)] += 1
            assert int(initial[t][slot(i, k)]) == 3 - len(earlier)
            prior[len(earlier), str((local[-1][2] + 1) % 7) in R] += 1
            assert low == m
            # Track whether the whole old prefix ever recovers.
            defects = set()
            for d, i0, k0, h1, c0 in events[t]:
                if d < injury or not (0 <= i0 < n and 0 <= k0 <= 8):
                    continue
                key = ("RB222BBRR" if i0 == n - 1 else "RB22222BR")[k0]
                if str((c0 + 1) % 7) in {"R": R, "B": "12", "2": "2"}[key]:
                    defects.discard((i0, k0))
                else:
                    defects.add((i0, k0))
                assert defects
            last_hurt.append((high - n, t, high, m))
            bad[gain < injury] += 1
        groups[predicted] += 1
        stage = "cross" if total else why
        first[stage, predicted] += 1
        # Include a loss elsewhere in the original supply as a competing event.
        trigger = done[0] + 19 if total else stop
        if injury < trigger:
            stage = "damage"
        first_contact[stage, predicted] += 1
        f = follow(t)
        if (z, j) != (2, 1):
            rolls[sign(t), bool(f)] += 1
            name = alt(t)
            if name != "-":
                assert (
                    home[t][0] == r + int(name[:2])
                    and home[t][4] == "34245554"
                    and home[t][5] == m
                )
                routes_seen[name, bool(m)] += 1
            if f:
                assert at_origin(t) == "launch"
                crossed["more" if f[1] > m else "less" if f[1] < m else "same"] += 1
        else:
            name = "39"
        out.append(
            [
                t,
                n,
                "U" if b == U else "V",
                r,
                z,
                j,
                m,
                sign(t),
                stage,
                total,
                high,
                low,
                hits[0] if hits else "",
                injury if burns else "",
                burns[0][1] if burns else "",
                burns[0][2] if burns else "",
                name,
                at_origin(t),
                *(f or ("", "")),
            ]
        )
    assert groups == Counter(flat=1047, gain=608, loss=130)
    print("First frontier event", sorted(first.items()))
    print("First event including damage", sorted(first_contact.items()))
    print(
        "Damaged after prior gain",
        bad[True],
        "largest transient gain on a loss",
        max(last_hurt),
    )
    print(
        "Prior hits and recovery of the one site",
        sorted(prior.items()),
        "paired at lag 24",
        duration[24],
    )
    print("Positions in a competing 42-block", dict(pairs))
    print("Other 30 preparations", sorted(extra.items()))
    print(
        "Wrong and later same-pose use", sorted(rolls.items()), sorted(crossed.items())
    )
    print("Alternative entries", sorted(routes_seen.items()))
    with open("competition.csv", "w") as f:
        csvout = csv.writer(f, lineterminator="\n")
        csvout.writerow(
            "start initial stripe contact site heading final outcome first_event completed_crossings peak low marker_time damage_time damage_layer damage_lane route first_pose launch length".split()
        )
        csvout.writerows(out)
    branch = [t for t in exact if cases[t][8] == 12 and sign(t) == "gain"]
    assert len(branch) == 25 and not any(map(follow, branch))
    assert all(home[t][5] == 0 and not core(home[t][4]) for t in branch if t in home)
    print(
        "Site 12 gains",
        len(branch),
        "first lanes",
        sorted(Counter(contact[t][1] for t in branch).items()),
        "unchanged at first layer-zero touch",
        sum(contact[t][5] == cases[t][10] for t in branch),
        "empty and failed core at home",
        sum(t in home for t in branch),
    )
    assert [t for t in exact if pop(t) == "empty" and follow(t)] == [23771117418]
    assert follow(23771117418) == (23771126362, 1)
    t = 81937455970
    run0 = [
        (d, i, h, c)
        for d, i, k, h, c in events[t]
        if 0 <= i < 4407 and k == 0 and d >= 93546085454 and d <= 93546094266
    ]
    assert run0 == [(93546085454 + 2 * i, 4406 - i, 2, 3) for i in range(4407)]
    assert (
        sum(routes_seen.values()) == 238
        and sum(v for (key, b), v in routes_seen.items() if b) == 233
    )


if __name__ == "__main__":
    broad_sample()
    race_sample()
