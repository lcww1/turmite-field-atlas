"""Merge the home-aligned scans and retain the final incomplete trip separately."""

from blocks import *

sys.path.insert(0, "report/witness")
import chain, radius, seven, columns, detour
from itertools import pairwise

W = Path("report/witness")
WATCH = [
    ("A-up if right", (47, 10, 3)),
    ("B north", (47, 9, 0)),
    ("A down if right", (47, 10, 1)),
    ("B south", (47, 9, 2)),
    ("low east", (42, 1, 1)),
    ("low west", (42, 1, 3)),
    ("high south", (42, 22, 2)),
    ("high north", (42, 22, 0)),
    ("marker", KEY),
    ("centre", CENTRE),
]


def record(live):
    rows = []
    names = []
    raw = bytearray()
    for block in sorted(Path("work/scan").glob("*.ok")):
        row = dict(
            zip(
                HEADER.split(","),
                map(int, block.read_text().strip().split(",")),
                strict=True,
            )
        )
        labels = list(csv.reader(block.with_suffix(".csv").open()))
        blob = block.with_suffix(".bin").read_bytes()
        need(len(blob) == len(labels) * SIZE)
        for t, u, which in labels:
            need(
                row["start"] <= int(t) < int(u) <= row["end"]
                and int(which) in (1, 2, 3)
            )
        names.extend(labels)
        raw.extend(blob)
        rows.append(row)
    need(
        rows[0]["start"] == T0
        and all(a["end"] == b["start"] for a, b in pairwise(rows))
    )
    ledgers = [r for r in scans() if r["kind"] in ("I", "C")][: len(rows) + 1]
    targets = []
    for j, r in enumerate(ledgers):
        t, f = cuts(R, r)
        d = digitfield(f)
        need(t == (T0 if j == 0 else rows[j - 1]["end"]), "clock")
        need(not columns.bad(d))
        for name, p in WATCH:
            z = orbit(p, d)
            v = colour(p, d)
            need(all(colour(k, d) == v for k in z), "alignment")
            targets.append(
                dict(
                    home=t,
                    checkpoint=r["t"],
                    label=name,
                    pose=p,
                    read=d[ix(p)],
                    size=len(z),
                    radius=min(map(radius0, z)),
                    linked=int(H in z),
                    phase_if_first=4 * v,
                )
            )
    tail = T1 - t
    if not live:
        need(len(rows) == 100 and ledgers[-1]["t"] == T1)
        # Cover every departure in the partial trip, if any.
        orig = d.copy()
        p = H
        paths = {z: orbit(z, orig) for z in [CENTRE, KEY]}
        for _ in range(tail):
            c = d[ix(p)]
            need(p not in paths)
            d[ix(p)] = (c + 1) % 10
            if c in (0, 4):
                need(all(orbit(z, d) == old for z, old in paths.items()))
            p = advance(p, c)
        need(p == pose(ledgers[-1]) and d == digitfield(board(ledgers[-1])))
        save("target-blocks.csv", rows)
        save("circuit-samples.csv", targets)
        (W / "moments.bin").write_bytes(raw)
        with (W / "moments.csv").open("w") as f:
            csv.writer(f, lineterminator="\n").writerows(names)
    states = [
        (*map(int, r), bytearray(raw[j * SIZE : (j + 1) * SIZE]))
        for j, r in enumerate(names)
    ]
    e, s = chain.analyse(states)
    cases = radius.explain(states, e, s)
    print(len(rows), "blocks through home", t, len(names), "replayed trips")
    chain.describe(e, s)
    if not live:
        for name, rs in [("openings", e), ("links", s), ("radius-tests", cases)]:
            if rs:
                save(name + ".csv", rs)
        prior = read("report/reference/prior-radius.csv")
        need(len(prior) == 250)
        save("all-radius.csv", prior + cases)
        for target in ["marker", "centre"]:
            histories = [r for r in prior + cases if r["target"] == target]
            print(
                target,
                len(histories),
                Counter(
                    "closer"
                    if int(r["delta"]) < 0
                    else "farther"
                    if int(r["delta"]) > 0
                    else "same"
                    for r in histories
                ),
                Counter(q["certificate"] for q in histories),
            )
        save("detours.csv", detour.test())
        save("columns.csv", columns.verify())
        couples, windows = seven.verify()
        save("paired-sites.csv", couples)
        save("seven-states.csv", windows)


def radius0(p):
    return max(abs(p[0]), p[1], -1 - p[1])


if __name__ == "__main__":
    record("--live" in sys.argv)
