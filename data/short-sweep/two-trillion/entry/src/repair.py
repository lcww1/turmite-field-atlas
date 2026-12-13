"""Expand the compact physical edit witnesses into exact sufficient repairs.

The table uses absolute east and north coordinates. Off-strip colours are
irrelevant. No ant reads them when the prescribed order is realised.
"""

from collections import defaultdict
from compare import rows, save, formatted
import gzip
from pathlib import Path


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
            dict(
                number=q["number"],
                east=start_x + x,
                north=start_y + y,
                old=old,
                new=new,
                first_wrong_without_this_change=mismatch,
            )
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
    for k in range(bound + 1):
        if k == bound:
            before = repaired.copy()
        for j, expected in enumerate(desired):
            value = repaired.get(pos, 0)
            assert w[value] == expected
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
    proof = dict(
        number=q["number"],
        clock=q["clock"],
        edits=len(changes),
        copies_before_test=bound,
        phase_steps=(bound + 1) * p,
        read_checks=checks,
        result="permanent",
    )
    return proof, changes


def build():
    strips = {s["number"]: s["colours"] for s in rows("edit-strips.csv.gz")}
    targets = {r["number"]: r["turns"] for r in rows("data/roster.csv")}
    all_changes = []
    proofs = []
    for q in rows("edits.csv"):
        n = q["number"]
        proof, changes = reconstruct(q, targets[n], strips[n])
        proofs.append(proof)
        all_changes.extend(changes)
    return proofs, all_changes


def check():
    proofs, changes = build()
    assert formatted(proofs) == Path("repair-checks.csv").read_text()
    assert (
        formatted(changes)
        == gzip.decompress(Path("repairs.csv.gz").read_bytes()).decode()
    )
    print(
        "Verified all",
        len(changes),
        "site changes and the resulting",
        len(proofs),
        "prescribed routes.",
    )


if __name__ == "__main__":
    proofs, changes = build()
    save("repair-checks.csv", proofs)
    save("repairs.csv.gz", changes)
    check()
