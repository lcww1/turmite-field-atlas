"""Adapted from two-trillion/entry/src/repair.py. Expand the compact physical edit witnesses into exact sufficient repairs.

The table uses absolute east and north coordinates. Off-strip colours are
irrelevant. No ant reads them when the prescribed order is realised.
"""

import subprocess
import sys
from collections import defaultdict
from pathlib import Path

from compare import formatted, rows, save, verify_projection


def reconstruct(q, target, witness):
    p = len(target)
    w = q["word"]
    m = len(w)
    phase = int(q["phase"])
    heading = int(q["heading"])
    assert q["mirror"] == "0"
    start_x, start_y = int(q["x"]), int(q["y"])
    desired = (target * 2)[phase : phase + p]
    pos = (0, 0)
    path = []
    d = heading

    def leave(pos, h, turn):
        h = (h + (1 if turn == "R" else -1)) % 4
        return (pos[0] + (0, 1, 0, -1)[h], pos[1] + (1, 0, -1, 0)[h]), h

    for a in desired:
        path.append(pos)
        pos, d = leave(pos, d, a)
    dx, dy = pos
    assert dx == int(q["east"]) and dy == int(q["north"]) and d == heading

    # Recover the actual incoming strip, omitting zeros, and identify
    # the earliest level and the last phase level of each class.
    def strip_key(x, y):
        z = x // dx
        return (x - z * dx, y - z * dy), z

    bounds = {}
    for x, y in path:
        base, z = strip_key(x, y)
        lo, hi = bounds.get(base, (z, z))
        bounds[base] = (min(z, lo), max(z, hi))
    entries = witness.split(".")
    assert not entries.pop() and len(entries) == len(bounds)
    original = {}
    bound = 1
    for (a, b), line in zip(sorted(bounds), entries):
        lo, hi = bounds[a, b]
        bound = max(bound, len(line), hi - lo + 1)
        for i, symbol in enumerate(line):
            if symbol != "0":
                original[a + (lo + i) * dx, b + (lo + i) * dy] = int(symbol, 36)
    assert len(original) == int(q["nonzero"])
    # Forward chronological enumeration instead of computing a site's
    # phase order by sorting. Every possibly incompatible site lies in the
    # first bound levels. All of its visits occur in the first bound copies.
    demands = defaultdict(list)
    for k in range(bound):
        for j, (x, y) in enumerate(path):
            demands[x + k * dx, y + k * dy].append((k * p + j + 1, desired[j]))
    repaired = original.copy()
    changes = []
    for (x, y), items in demands.items():
        old = original.get((x, y), 0)
        mismatch = next(
            (t for i, (t, a) in enumerate(items) if w[(old + i) % m] != a), 0
        )
        if not mismatch:
            continue
        new = next(
            c
            for c in range(m)
            if all(w[(c + i) % m] == a for i, (t, a) in enumerate(items))
        )
        repaired[x, y] = new
        changes.append(
            {
                "number": q["number"],
                "east": start_x + x,
                "north": start_y + y,
                "old": old,
                "new": new,
                "first_wrong_without_this_change": mismatch,
            }
        )
    changes.sort(key=lambda s: s["first_wrong_without_this_change"])
    assert len(changes) == int(q["edits"])
    assert changes[0]["first_wrong_without_this_change"] == 1
    assert changes[0]["new"] == int(q["first_edit"])
    assert (
        changes[1]["first_wrong_without_this_change"] if len(changes) > 1 else 0
    ) == int(q["next_failure"])
    # Run the fully repaired strip physically. The chosen bound may exceed
    # the first aligned period. Store an exact future-colour certificate.
    pos = (0, 0)
    d = heading
    reads = []
    canonical = [int(q["read"]) for q in rows("data/period.csv")]
    for k in range(bound + 1):
        if k == bound:
            before = repaired.copy()
        for j, expected in enumerate(desired):
            value = repaired.get(pos, 0)
            assert w[value] == expected
            reads.append(value)
            repaired[pos] = (value + 1) % m
            pos, d = leave(pos, d, w[value])
        assert pos == ((k + 1) * dx, (k + 1) * dy) and d == heading

    def future(x, y):
        b, z = strip_key(x, y)
        return b in bounds and z >= bounds[b][0] + bound

    checks = 0
    for x, y in set(before) | {(a - dx, b - dy) for a, b in repaired}:
        if future(x, y):
            assert before.get((x, y), 0) == repaired.get((x + dx, y + dy), 0)
            checks += 1
    assert checks > 0
    wrong = [j for j, z in enumerate(reads) if z != canonical[(phase + j) % p]]
    assert not wrong or max(wrong) < bound * p
    proof = {
        "number": q["number"],
        "clock": q["clock"],
        "edits": len(changes),
        "copies_before_test": bound,
        "phase_steps": (bound + 1) * p,
        "read_checks": checks,
        "maximum_colour": max(reads),
        "initial_read_differences": len(wrong),
        "aligned_from_offset": max(wrong, default=-1) + 1,
        "result": "permanent",
    }
    return proof, changes


# Deliberate illustrative selection after the outcomes. No predictor changes.
# One-site repairs at the landmark and final screens. Both 251-turn matches
# tied for longest among the 187 observed at follow-up.
examples = [
    ("landmark", "07-5"),
    ("follow", "41-5"),
    ("follow", "10-3"),
    ("follow", "15-3"),
]
folder = Path("examples")
target = Path("data/turns.txt").read_text().strip()


def cases():
    result = []
    for stage, i in examples:
        record = next(r for r in rows(stage + ".csv") if r["id"] == i)
        path = [z for z in rows(stage + "-samples.csv.gz") if z["id"] == i]
        a = next(
            z
            for z in rows(stage + "-strips.csv.gz")
            if z["id"] == i
            and z["kind"] == "longest"
            and int(z["clock"]) == int(record["failed_move"]) - 1
        )
        q = dict(stage=stage, number=record["number"], word=record["word"], **a)
        verify_projection(q["word"], target, q, q["colours"])
        proof, changes = reconstruct(q, target, q["colours"])
        guard = max(abs(int(path[-1][k])) for k in ("left", "right", "bottom", "top"))
        assert changes[0]["east"] == int(a["x"]) and changes[0]["north"] == int(a["y"])
        assert int(a["run"]) == int(record["match"])
        assert int(a["edits"]) == int(record["edits"])
        result.append((q, proof, changes, guard))
    left, right = result[0][0], result[1][0]
    assert all(
        left[k] == right[k]
        for k in ("phase", "heading", "mirror", "read", "first_edit", "colours")
    )
    assert left["nonzero"] == right["nonzero"] == "45"
    assert (int(right["x"]) - int(left["x"]), int(right["y"]) - int(left["y"])) == (
        -648,
        -678,
    )
    assert result[3][2][-1]["first_wrong_without_this_change"] == 545
    assert [x[1]["aligned_from_offset"] for x in result] == [1, 1, 0, 4]
    assert rows("data/period.csv")[194]["read"] == "6"
    first = rows("landmark.csv")
    later = rows("follow.csv")
    assert [q["id"] for q in first if q["stop"] == "budget" and q["edits"] == "1"] == [
        "07-5"
    ]
    assert [q["id"] for q in later if q["edits"] == "1"] == ["41-5"]
    assert max(int(q["match"]) for q in later) == 251
    assert [q["id"] for q in later if q["match"] == "251"] == ["10-3", "15-3"]
    return result


def cuts(moves):
    return sorted({1, max(len(moves) - 1, 1), len(moves)})


def physical(engine, q, moves, guard, cut):
    args = [
        engine,
        q["word"],
        target,
        q["clock"],
        q["x"],
        q["y"],
        q["heading"],
        q["read"],
        q["first_edit"],
        q["run"],
        q["phase"],
        guard,
        moves[cut]["first_wrong_without_this_change"] if cut < len(moves) else 0,
    ]
    for change in moves[1:cut]:
        args.extend(change[k] for k in ("east", "north", "old", "new"))
    out = subprocess.check_output([str(z) for z in args], text=True).strip().split(",")
    assert out.pop() == q["colours"]
    names = [
        "verdict",
        "first_failure",
        "failure_x",
        "failure_y",
        "failure_read",
        "copies_before_test",
        "read_checks",
    ]
    result = dict(
        id=q["id"],
        stage=q["stage"],
        guard=guard,
        changes=cut,
        **dict(zip(names, out, strict=True)),
    )
    print(result, flush=True)
    return result


def verify_physical(physical_records, q, changes, guard):
    for cut in cuts(changes):
        r = next(physical_records)
        assert (r["id"], r["stage"], int(r["guard"]), int(r["changes"])) == (
            q["id"],
            q["stage"],
            guard,
            cut,
        )
        if cut == len(changes):
            assert r["verdict"] == "permanent" and int(r["first_failure"]) == 0
            assert int(r["read_checks"]) > 0 and int(r["copies_before_test"]) >= 0
            continue
        # A direct chronological check of the predicted next divergence.
        assert r["verdict"] == "break"
        t = changes[cut]["first_wrong_without_this_change"]
        assert int(r["first_failure"]) == t
        x, y, h = (int(q[k]) for k in ("x", "y", "heading"))
        visits = defaultdict(int)
        for j in range(t - 1):
            visits[x, y] += 1
            h = (
                h + (1 if target[(int(q["phase"]) + j) % len(target)] == "R" else -1)
            ) % 4
            x += (0, 1, 0, -1)[h]
            y += (1, 0, -1, 0)[h]
        assert (x, y) == (changes[cut]["east"], changes[cut]["north"])
        value = (changes[cut]["old"] + visits[x, y]) % len(q["word"])
        assert q["word"][value] != target[(int(q["phase"]) + t - 1) % len(target)]
        assert (x, y, value) == tuple(
            int(r[k]) for k in ("failure_x", "failure_y", "failure_read")
        )


def verify():
    reports = []
    changes = []
    actual = iter(rows(folder / "blank-replay.csv"))
    for q, proof, moves, guard in cases():
        reports.append(
            dict(
                id=q["id"],
                stage=q["stage"],
                matched=q["run"],
                phase=q["phase"],
                heading=q["heading"],
                dx=q["east"],
                dy=q["north"],
                **proof,
            )
        )
        changes.extend(dict(id=q["id"], **m) for m in moves)
        verify_physical(actual, q, moves, guard)
    assert next(actual, None) is None
    assert formatted(changes) == (folder / "changes.csv").read_text()
    assert formatted(reports) == (folder / "certificates.csv").read_text()
    print(
        "Four interventions checked from retained strips, including the three partial failures."
    )


def run(engine):
    physical_records = []
    reports = []
    changes = []
    folder.mkdir(exist_ok=True)
    for q, proof, moves, guard in cases():
        for cut in cuts(moves):
            physical_records.append(physical(engine, q, moves, guard, cut))
        reports.append(
            dict(
                id=q["id"],
                stage=q["stage"],
                matched=q["run"],
                phase=q["phase"],
                heading=q["heading"],
                dx=q["east"],
                dy=q["north"],
                **proof,
            )
        )
        changes.extend(dict(id=q["id"], **m) for m in moves)
    save(folder / "blank-replay.csv", physical_records)
    save(folder / "changes.csv", changes)
    save(folder / "certificates.csv", reports)
    verify()


if __name__ == "__main__":
    if len(sys.argv) > 1:
        run(sys.argv[1])
    else:
        verify()
