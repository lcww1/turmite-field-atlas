"""Direct replay of short local observations at translated and rotated placements."""

import ast, struct, csv
from collections import Counter
import chain
from chain import P, require, ring, ix, home, dist, MARK
from seven import CYCLE

KEYS = ["after_open", "split", "exact_eight"]


def verify(rows=None, frames=None, verbose=True):
    if rows is None:
        with (P.parent / "data/translated.csv").open() as f:
            rows = [{k: int(v) for k, v in r.items()} for r in csv.DictReader(f)]
    if frames is None:
        frames = (P.parent / "data/analogues.bin").read_bytes()
    ends = sorted({r[name] for r in rows for name in KEYS if r[name]})
    require(len(frames) == 20072 * len(ends))
    slices = {
        u: (
            struct.unpack_from("<Q", frames, j * 20072)[0],
            bytearray(frames[j * 20072 + 8 : (j + 1) * 20072]),
        )
        for j, u in enumerate(ends)
    }
    circ = ast.literal_eval(
        (P.parent / "lean/PairGate26.lean")
        .read_text()
        .split("def circuit : List Pose :=", 1)[1]
        .split("\n\n", 1)[0]
        .strip()
    )
    out = []
    for r in rows:
        k = r["rotation"]

        def rotate(p):
            x, y, h = p
            x -= 47
            y -= 10
            for _ in range(k):
                x, y = y, -x
            return x + r["x"], y + r["y"], (h + k) % 4

        full = list(map(rotate, circ))
        target = list(map(rotate, CYCLE))
        a, b = full[0], full[4]
        spot = lambda p: ix(*p[:2])

        def digits(d):
            return d[spot(a)], d[spot(b)]

        for key in KEYS:
            if not r[key]:
                continue
            end = r[key]
            t, d = slices[end]
            f = d.copy()
            trip = home(f)
            require(max(d) < 10 and t + len(trip) == end and t >= r["home"])
            placed = [v[:3] for v in trip]
            require(placed == ring(d, chain.HOME))
            da, db = digits(d)
            ea, eb = digits(f)
            obs = dict(
                x=r["x"],
                y=r["y"],
                rotation=k,
                event=key,
                home=t,
                end=end,
                moves=len(trip),
                a=da,
                b=db,
                next_a=ea,
                next_b=eb,
                marker=target[0],
            )
            if key == "after_open":
                require(t == r["opening_home"] and t % 8 == r["switch_phase"])
                require(ring(d, a) == full[:4] and ring(d, b) == full[4:])
                require(
                    not set(placed).intersection(full)
                    and da == db
                    and ea == eb == r["paired"]
                )
                sites = {u[:2] for u in full}
                j = next(
                    i for i, v in enumerate(trip) if v[:2] in sites and v[3] in (0, 4)
                )
                x, y, h, c = trip[j]
                require(
                    c == 0
                    and r["switch"] == t + j
                    and ix(x, y) == r["site"]
                    and h == r["heading"]
                )
                require((x, y, (h + 2) % 4) == full[r["port"]] and (x, y) != b[:2])
            if key == "split":
                require(
                    t == r["split_home"]
                    and t >= r["after_open"] > 0
                    and da == db
                    and ea != eb
                )
                pa = (a[0], a[1], (a[2] + (2 if 1 <= da <= 4 else 0)) % 4)
                require((int(pa in placed), int(b in placed)) == (r["up_a"], r["up_b"]))
                require(
                    (pa in placed) != (b in placed)
                    and (ea, eb) == (r["digit_a"], r["digit_b"])
                )
            extra = dict(
                before="",
                after="",
                delta="",
                joins="",
                cuts="",
                failed="",
                hit="",
                last_cut="",
            )
            if key == "exact_eight":
                require(ring(f, target[0]) == target and ring(d, target[0]) != target)
                old = chain.TARGETS
                try:
                    chain.TARGETS = [("other", target[0], 1)]
                    data, steps = chain.analyse([(t, end, 1, d)])
                finally:
                    chain.TARGETS = old
                z = data[0]
                extra.update(
                    before=z["radius_before"],
                    after=z["radius_after"],
                    delta=z["change"],
                    joins=z["joins"],
                    cuts=z["cuts"],
                    failed=z["failed"],
                    hit=z["physical"],
                    last_cut=z["last_cut"],
                )
            out.append(obs | extra)
    if verbose:
        print(
            "Replayed",
            len(slices),
            "distinct full trips.",
            Counter(r["event"] for r in out),
        )
        print(
            "Eight-pose formation (failed, physical, radius change)",
            Counter(
                (r["failed"], r["hit"], r["delta"])
                for r in out
                if r["event"] == "exact_eight"
            ),
        )
        for r in out:
            if r["failed"] == 1 and r["delta"] > 0:
                print("Outward", r["home"], r["marker"], r["before"], r["after"])
    return out


if __name__ == "__main__":
    verify()
