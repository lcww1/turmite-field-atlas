"""Predict first access and the next return from the detached board.

No future boards are input to forecast(). The sample uses the preceding home at each block start.
Targets are poses, so the two headings at a site are never conflated.
"""

from reconnect import *
import gzip

S = (0, 0, 2)
D = (0, -1, 3)
T = (0, -1, 1)
N = (1, -1, 0)


def flip(p):
    return p[:2] + (p[2] ^ 2,)


def value(f, p):
    return f[ix(*p[:2])]


def fit(f, b):
    # The link trip is finished, its successor has not been taken.
    east = right(value(b, HOME))
    if east:
        if right(value(b, E)) or not right(value(f, E)):
            return "other", None
        pre, entry, exit, post = [HOME, E], W, N, [N, D]
    else:
        if not right(value(f, HOME)):
            return "other", None
        pre, entry, exit, post = [HOME], S, T, [T]
    old = ring(f, entry)
    if exit not in old:
        return "separate", None
    interior = old[1 : old.index(exit)]
    if HOME in interior:
        return "home", None
    if any(right(value(f, p)) != right(value(b, p)) for p in interior):
        return "altered", None
    return ("east" if east else "west"), pre + interior + post


def stitch(f, tr):
    """The old permutation, reconnected at exactly the net turn changes."""
    count = Counter((x, y) for x, y, h, c in tr)
    switched = {
        (x, y)
        for (x, y), n in count.items()
        if right(f[ix(x, y)]) != right((f[ix(x, y)] + n) % 10)
    }
    predicted = []
    cache = {}
    blocks = 0
    cycles = 0
    p = HOME
    while True:
        predicted.append(p)
        if p[:2] in switched:
            blocks += 1
            p = flip(p)
        if p not in cache:
            arc = ring(f, p)
            cache.update(zip(arc, arc[1:] + arc[:1]))
            cycles += 1
        p = cache[p]
        if p == HOME:
            break
        require(len(predicted) < 40128)
    return predicted, blocks, cycles


def forecast(start, seed=W, limit=None):
    old = ring(start, seed)
    if HOME in old:
        return
    if limit is None and not right(value(start, E)):
        return
    bound = fuel(value(start, HOME), value(start, E)) if limit is None else limit
    sites = set(old)
    f = start.copy()
    elapsed = 0
    for j in range(1, bound + 1):
        b = f.copy()
        tr = home(b)
        for k, (*coord, c) in enumerate(tr):
            if c in (0, 4) and flip(tuple(coord)) in sites:
                method, next_trip = fit(f, b)
                combined, hops, cycles = stitch(f, tr)
                if next_trip is not None:
                    require(combined == next_trip)
                return (
                    j,
                    elapsed + k,
                    tuple(coord),
                    method,
                    combined,
                    elapsed + len(tr),
                    hops,
                    cycles,
                )
        f = b
        elapsed += len(tr)
    if limit is None:
        raise ValueError("no first opening")


def confirm(start, clock, what, target=W):
    j, delay, point, method, next_trip, due, hops, cycles = what
    f = start.copy()
    elapsed = 0
    first = None
    route = ring(f, target)
    require(HOME not in route)
    for i in range(1, j + 1):
        trip = home(f.copy())
        for x, y, h, c in trip:
            f[ix(x, y)] = (c + 1) % 10
            if c in (0, 4) and first is None:
                current = ring(f, target)
                if current != route:
                    require(
                        HOME in current
                        and elapsed == delay
                        and point == (x, y, h)
                        and i == j
                    )
                    first = elapsed
            elapsed += 1
    require(first == delay and elapsed == due)
    actual = [v[:3] for v in home(f)]
    require(next_trip == actual, "splice", clock)
    off = actual.index(target) if target in actual else ""
    return dict(
        start=clock,
        pair=f"{value(start, HOME)}{value(start, E)}",
        size=len(route),
        limit=fuel(value(start, HOME), value(start, E))
        if W in route and right(value(start, E))
        else "",
        trip=j,
        opening=clock + delay,
        at=point,
        method=method,
        hops=hops,
        cycles=cycles,
        short_form=int(method in ("east", "west")),
        last_home=clock + due,
        next_length=len(actual),
        common=len(set(actual).intersection(route)),
        offset=off,
        arrival=(clock + due + off if off != "" else ""),
    )


def cases(boards, rows):
    data = {t: f for t, u, m, f in boards}
    goals = {name: tgt for name, tgt, _ in TARGETS}
    out = []
    for r in rows:
        f = data[r["departure"]].copy()
        home(f)
        z = goals[r["target"]]
        result = confirm(f, r["start"], forecast(f), z)
        require(
            result["opening"] == r["opening"]
            and result["arrival"] == r["arrival"]
            and result["trip"] == r["trip"]
        )
        out.append(dict(target=r["target"], **result))
    return out


def near(boards, e, s):
    data = {t: f for t, u, m, f in boards}
    goals = {name: tgt for name, tgt, _ in TARGETS}
    rows = []
    for r in e:
        if r["next_home"] or r["radius_after"] > 1:
            continue
        z = goals[r["target"]]
        t = r["end"]
        if t + 129 * 40128 > 24 * 10**12:
            continue
        f = data[r["home"]].copy()
        home(f)
        v = forecast(f, z, 128)
        if v is None:
            print("No opening within 128 trips", t)
            continue
        a = confirm(f, t, v, z)
        measured = next(q for q in s if q["target"] == r["target"] and q["clock"] >= t)
        require(measured["event"] == "join" and measured["clock"] == a["opening"])
        found = next(
            q for q in e if q["target"] == r["target"] and q["home"] == measured["home"]
        )
        require(
            found["end"] == a["last_home"]
            and found["next_home"] == int(a["arrival"] != "")
        )
        if a["arrival"] != "":
            hit = next(
                q for q in e if q["target"] == r["target"] and q["home"] == found["end"]
            )
            require(hit["entry"] == a["offset"] and hit["moves"] == a["next_length"])
        rows.append(dict(target=r["target"], **a))
    return rows


def sample(path):
    results = []
    with gzip.open(path, "rb") as src:
        n = 0
        while raw := src.read(20072):
            clock = int.from_bytes(raw[:8], "little")
            f = bytearray(raw[8:])
            require(len(raw) == 20072 and 0 <= 2 * 10**12 + n * 10**10 - clock < 40128)
            n += 1
            event = forecast(f)
            if event:
                results.append(confirm(f, clock, event))
    print(
        n,
        "checkpoints",
        len(results),
        "eligible",
        Counter(r["trip"] for r in results),
        Counter(r["method"] for r in results),
    )
    print(
        "W at following home by method",
        Counter((r["method"], r["offset"] != "") for r in results),
    )
    return results


def compare(name, rows):
    require(
        [{k: str(v) for k, v in r.items()} for r in rows]
        == list(csv.DictReader((P / name).open()))
    )


if __name__ == "__main__":
    boards = list(frames())
    routes = cases(boards, run(boards, *analyse(boards)))
    compare("bridge.csv", routes)
    compare("near.csv", near(boards, *analyse(boards)))
    for r in routes:
        print(
            r["target"],
            r["start"],
            r["method"],
            r["next_length"],
            r["offset"],
            r["arrival"] or "miss",
        )
    compare("grid.csv", sample(P / "grid.gz"))
