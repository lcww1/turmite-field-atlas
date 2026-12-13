"""Checks of control templates and the four distinct limiting statistics."""

from series import summary, rows, root, delta
import json, hashlib

if not __debug__:
    raise RuntimeError("Assertions required")
data, sets = summary()
assert set(sets) == {(12, 10, 12), (10, 10, 8), (10, 16, 14), (12, 12, 14)}
assert [{k: str(v) for k, v in d.items()} for d in data] == rows("output/series.csv")
native = (root / "checks.log").read_text().splitlines()
assert len(native) == len(data) * 2 == 18
for d, first, second in zip(data, native[::2], native[1::2]):
    t, x, y, h, a, l, r, b, u, _, _ = map(int, first.split(","))
    assert (t, x, y, h, a, r - l + 1, u - b + 1) == (
        d["T"],
        d["x"],
        d["y"],
        0,
        d["area"],
        d["width"],
        d["height"],
    )
    assert second.split()[0] == d["word"]
    for key, col in (
        ("comparisons", "checks"),
        ("closure", "sites"),
        ("base", "duration"),
        ("gain", "new_cells"),
    ):
        assert int(second.split(key + " ")[1].split()[0]) == d[col]
    assert second.endswith("failures 0")
assert sum(d["checks"] for d in data) == 18101
assert {r["word"] for r in rows("compatible.csv") if r["paired92"] == "True"} == set(
    "LRLLL LRLLLL LRLLLLL LRLLLRL LRLLLLLL LRLLLLRL LRLLLRLR".split()
)
assert {r["word"] for r in rows("compatible.csv") if r["display"] == "square"} == {
    r["word"] for r in data[:7]
}
records = rows("matches.csv")
assert len(records) == 72
for sig, (origin, seeds) in sets.items():
    for q in seeds:
        w = q["rule"]
        assert q == json.loads(
            (root / "output" / (origin + "-to-" + w + ".json")).read_text()
        )
        checks = {
            int(r["time"]): r
            for r in records
            if r["template"] == origin and r["word"] == w
        }
        assert len(checks) == 9
        x, y, d, _ = q["head"]
        grid = {(a, b): v for a, b, v in q["cells"]}
        for t in range(max(checks) + 1):
            v = grid.get((x, y), 0)
            if t in checks:
                observed = checks[t]
                assert [int(observed[i]) for i in ("x", "y", "d", "read")] == [
                    x,
                    y,
                    d,
                    v,
                ]
                body = dict(
                    format=q["format"],
                    step=t,
                    rule=w,
                    head=[x, y, d, 1],
                    cells=sorted(
                        ([i, j, c] for (i, j), c in grid.items() if c),
                        key=lambda p: (p[1], p[0]),
                    ),
                )
                raw = json.dumps(body, sort_keys=True, separators=(",", ":")) + "\n"
                assert hashlib.sha256(raw.encode()).hexdigest() == observed["sha256"]
            grid[x, y] = (v + 1) % len(w)
            d = (d + (1 if w[v] == "R" else -1)) % 4
            x += delta[d][0]
            y += delta[d][1]
assert len(rows("samples.csv")) == 343
print(
    "All nine raw closures, 343 earlier short samples, seven prior ring endpoints, four distinct limits and 72 stored external state hashes checked."
)
