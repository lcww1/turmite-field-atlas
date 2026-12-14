"""Reproduce the recorded finite comparisons and seed data, with optional blank replay."""

from pathlib import Path
import sys, hashlib, subprocess
from primary import fixture, compare, tables, query
from certify import Block, cyclic
from catalogue import data, panel, content, rows
from replay import changes, initial, replay, WORD
from example import verify as verify_seeds
from make_formal import generate
from stretch import Stretch

if not __debug__:
    raise RuntimeError("assertions required")
ROOT = Path(__file__).resolve().parent


def equal(first, second):
    assert first.read_bytes() == second.read_bytes(), (first, second)


def clipped_east():
    # The reference is loaded separately from the short sixteen-letter clock.
    from catalogue import templates

    return next(m for m in templates() if m.w == cyclic(16, 3))


def raw_records(m, build):
    capture = {30: None, 32: None}
    g, events = replay(capture=capture)
    assert capture[32] == m.start and capture[30] == initial(data / "before.csv")
    assert events == changes(data / "primary-extents.csv")[: len(events)]
    summary = rows(data / "entrances.csv")
    post = next(q for q in summary if q["word"] == WORD)
    assert content(g) == post["raw_sha256"]
    later = Block(WORD, g, events[-1], 8)
    assert later.verify((-1, -2, -1, -1))
    assert len(later.checks) == 4442
    for h, expected in [(30, capture[30]), (32, m.start), (128, g)]:
        path = build / "check"
        result = subprocess.check_output(
            [build / "jump", "16", "1", str(h), "100000000", path], text=True
        )
        _, _, ok, t, a, x, y, d, l, r, b, u, rights = map(int, result.split(","))
        assert ok == 0 and (t, a, x, y, d, l, r, b, u) == next(
            e[:9] for e in events if e[4] == 0 and e[8] == h
        )
        assert initial(build / "check.start.csv") == expected
        assert rights == sum(
            2 * (v // 16) + int(v % 16 > 1) + int(v % 16 > 14)
            for v in expected.values()
        )
    for h, expected in [(32, m.start), (128, g), (1024, None)]:
        path = build / "check"
        args = [build / "trace", WORD, str(h), "1000000000", path]
        if h != 1024:
            args.append("save")
        subprocess.run(args, check=True, stdout=subprocess.DEVNULL)
        if expected is not None:
            assert initial(build / "check.start.csv") == expected
        else:
            equal(build / "check.extents.csv", data / "primary-extents.csv")
            equal(build / "check.samples.csv", data / "primary-samples.csv")
    # Independent prefix checks including poses inside repeated strips.
    for k in [0, 1, 2, 3, 8, 17, 24]:
        from primary import clock

        q = Stretch(m, WORD)
        for i, (x, y, d, v, idx) in enumerate(q.lift(k)):
            row = query(m, clock(k) + i)
            assert row[2:5] == (x, y, d) and row[-1] == v
    print(
        "Sparse, direct Python and event-based native replays agree on the full raw boards at h = 30, 32 and 128."
    )


def detailed_panel(dest):
    models, classes, aligned = panel(data, dest)
    assert (
        len(models) == 83 and len(set(classes.values())) == 43 and len(aligned) == 545
    )
    for a, b, j, shift, t, u, rotation, dx, dy in aligned:
        assert (j, shift, rotation, dx, dy) == (0, 0, 0, 0, 0)
    for fn in "blocks markers aligned classes six-comparisons".split():
        equal(dest / (fn + ".csv"), data / (fn + ".csv"))
    m = {x.w: x for x in models}
    p, q = m[cyclic(13, 3)], m[cyclic(14, 3)]
    assert [g.size(0) for g in p.gaps] == [g.size(0) for g in q.gaps]
    assert p.compare(q)[0][0] == "raw"
    print("Equal marker gaps alone fail for n=13 and 14 on the east side.")


def main():
    folder = Path(sys.argv[1])
    folder.mkdir(exist_ok=True)
    if (ROOT / "SHA256SUMS").is_file():
        for row in (ROOT / "SHA256SUMS").read_text().splitlines():
            sha, name = row.split("  ", 1)
            assert hashlib.sha256((ROOT / name).read_bytes()).hexdigest() == sha, name
    assert (
        hashlib.sha256((ROOT / "prediction.md").read_bytes()).hexdigest()
        == "2bbcdae2cd251f60b10d1a5edefc91bef73b4c7276b1da3261efb710e81d3ad8"
    )
    m = fixture()
    compare(m)
    tables(m, folder)
    for name in [
        "primary-lap.csv",
        "primary-parts.csv",
        "primary-sites.csv",
        "primary-checks.csv",
        "queries.csv",
    ]:
        equal(folder / name, data / name)
    detailed_panel(folder)
    east = clipped_east()
    verify_seeds(m, east, ROOT / "seeds")
    if len(sys.argv) > 2:
        raw_records(m, folder)
        generate(folder, m)
        for fn in ["Small", "Sixteen", "Twelve", "East"]:
            equal(folder / (fn + ".lean"), ROOT / (fn + ".lean"))
        print("Recovered the four kernel input files byte for byte.")
    print("Verified primary tables, exploratory catalogue and finite seeds.")


if __name__ == "__main__":
    main()
