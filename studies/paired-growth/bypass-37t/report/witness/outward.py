"""Four variants of one measured trip. Only the first starts on the blank walk."""

from balance import faults
from chain import *
from radius import explain

T = 15585995662900
EDIT_A = [(47, 10, 7, 1), (28, 10, 6, 0)]
EDIT_B = [(47, 8, 8, 0), (50, 8, 2, 4)]


def edit(f, changes):
    d = f.copy()
    for x, y, old, new in changes:
        for h in (y, -1 - y):
            require(d[ix(x, h)] == old)
            d[ix(x, h)] = new
    return d


def sources():
    initial = bytearray((P / "original-588.bin").read_bytes())
    for name, patch in [
        ("measured", []),
        ("A", EDIT_A),
        ("B", EDIT_B),
        ("both", EDIT_A + EDIT_B),
    ]:
        yield name, edit(initial, patch)


def check():
    data = []
    results = []
    for name, start in sources():
        d = start.copy()
        tr = home(d)
        for f in (start, d):
            require(not any(faults(f)))
            require(
                all(
                    f[ix(x, y)] == f[ix(x, -1 - y)]
                    for y in range(76)
                    for x in range(-55, 77)
                )
            )
        poses = [q[:3] for q in tr]
        if name == "measured":
            original = tr
            saved = poses
        changed = [
            k for k, (a, b) in enumerate(zip(tr, original, strict=True)) if a != b
        ]
        require(poses == saved and len(tr) == 588 and len(set(poses)) == 588)
        require(len(changed) == (2 if name in ("B", "both") else 0))
        require(all(tr[j][:2] in ((47, 8), (47, -9)) for j in changed))
        boards = [(T, T + 588, 1, start)]
        rows, steps = analyse(boards)
        require(len(rows) == 1 and rows[0]["failed"])
        r = explain(boards, rows, steps)[0]
        require((r["before"], r["after"]) == (41, 46 if name == "both" else 41))
        require(rows[0]["joins"] == {"measured": 2, "A": 4, "B": 4, "both": 1}[name])
        if name == "both":
            require(
                [(s["offset"], s["event"], s["site"]) for s in steps]
                == [(267, "join", (46, 9, 1)), (269, "cut", (47, 8, 1))]
            )
            require(r["certificate"] == "open" and len(ring(d, MARK)) == 8)
        results.append(
            dict(
                case=name,
                changed_reads=" ".join(map(str, changed)),
                moves=len(tr),
                joins=rows[0]["joins"],
                cuts=rows[0]["cuts"],
                start_radius=r["before"],
                end_radius=r["after"],
                certificate=r["certificate"],
                start_size=len(ring(start, MARK)),
                end_size=len(ring(d, MARK)),
                first_broken_turn=r["first_change"],
            )
        )
        data.extend(
            dict(
                case=name,
                offset=s["offset"],
                event=s["event"],
                site=s["site"],
                read=s["read"],
            )
            for s in steps
        )
    return results, data


if __name__ == "__main__":
    for r in check()[0]:
        print(r)
