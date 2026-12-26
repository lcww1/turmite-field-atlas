"""Read only fully flushed records. Compare the two consecutive first landings."""

from observe import *
from axis import cuts, reverse_arc, sprout

FOLDER = Path("work/run")


def scans():
    for f in sorted(FOLDER.glob("*.csv")):
        if not f.stat().st_size:
            continue
        yield from records(str(f)[:-4])


def rawtest():
    raw = "0021" + "0011" * 65 + "0002" + "1001" * 75 + "10"
    z = (-56, 76, 0)
    u = {}
    f = {}
    for c in map(int, raw):
        p = z[:2]
        u.setdefault(p, c)
        f.setdefault(p, c)
        need(f[p] % 10 == c, "prediction")
        z = move(R, z, f)
    need(z == (77, -77, 2) and len(u) == 569 and len(raw) == 570, "rule")
    return u, raw


def final_test(first, second):
    from prepare import seed

    even = seed("arrival-152")
    t = first["t"]
    delta = second["t"] - t
    u, raw = rawtest()
    start = board(even)
    new = board(first, True)
    touches = [
        (p, new[p][0] - start.get(p, 0), new[p][1] - 1)
        for p in u
        if p in new and new[p][0] != start.get(p, 0)
    ]
    z = pose(first)
    f = board(first)
    l, r, b, h = [first[k] for k in ["west", "east", "south", "north"]]
    out = []
    for j in range(min(delta, 100000)):
        c = f.get(z[:2], 0) % 10
        out.append(
            dict(offset=j, t=t + j, x=z[0], y=z[1], heading=z[2], colour=c, turn=R[c])
        )
        z = move(R, z, f)
        l = min(l, z[0])
        r = max(r, z[0])
        b = min(b, z[1])
        h = max(h, z[1])
        need(1 + max(r - l, h - b) == (153 if j + 1 < delta else 154), "arrival")
    if delta <= 100000:
        need(f == board(second) and z == pose(second), "board disagreement")
    reads = "".join(str(row["colour"]) for row in out)
    turns = "".join(row["turn"] for row in out)
    result = dict(
        entry=t,
        finish=second["t"],
        gap=delta,
        entry_pose=pose(first),
        end_pose=pose(second),
        expected_start=pose(first) == (-56, 76, 0),
        expected_end=pose(second) == (77, -77, 2),
        colours=reads == raw,
        turns=turns == "RRLL" * 66 + "RRRL" + "LRRL" * 75 + "LR",
        touched=len(touches),
        writes=sorted(touches)
        == sorted([((76, -76), 1, even["t"]), ((-55, 75), 1, t - 2)]),
        exact_end=delta <= 100000,
    )
    save("observed-crossing.csv", out)
    save("score.csv", [result])
    print("Score:", result)
    print("Timing of writes:", touches[:8])


def main():
    a = list(scans())
    r = max(a, key=lambda r: r["t"])
    e = {q["side"]: q for q in a if q["kind"] == "E"}
    print(
        "Clock",
        r["t"],
        "side",
        r["side"],
        "visits",
        r["visited"],
        "contacts",
        sum(q["kind"] == "A" for q in a),
    )
    if e:
        print("landings", [(s, v["t"], pose(v)) for s, v in sorted(e.items())[:6]])
    if 153 in e and 154 in e:
        final_test(e[153], e[154])
    elif not e:
        u, raw = rawtest()
        f = board(r)
        missing = [
            (p, f.get(p, 0) % 10, c) for p, c in u.items() if f.get(p, 0) % 10 != c
        ]
        print("Remaining colours", len(missing), missing[:3])


if __name__ == "__main__":
    main()
