"""Compare all observed 272-turn periods, allowing phase and global reflection.

This retrospective description is separate from the score analysis. The
geometrical proof works on the quotient by translation (2, 2). A unit edge
has a unique lesser endpoint (x, y), and the triple (y-x, x mod 2, axis)
therefore fixes its infinite orbit. The optimal overlap is exact.
"""

from collections import defaultdict
from pathlib import Path
from compare import rows, save, formatted, draw


folder = Path("examples")
target = Path("data/turns.txt").read_text().strip()
p = len(target)
flip = str.maketrans("LR", "RL")


def rotations(t):
    for mirror, side in enumerate((t, t.translate(flip))):
        for k in range(p):
            yield mirror, k, (side * 2)[k : k + p]


def classes(turns):
    """Try each orthogonal integer transform mapping the diagonal to itself.

    Both directions of translation count for an undirected drawing. Reversing
    time is never allowed in the accompanying ordered comparison.
    """
    x = y = h = 0
    path = [(x, y)]
    for r in turns:
        h = (h + (1 if r == "R" else -1)) % 4
        x += (0, 1, 0, -1)[h]
        y += (1, 0, -1, 0)[h]
        path.append((x, y))
    assert h == 0 and abs(x) == abs(y) == 2
    for swap in (0, 1):
        for a in (1, -1):
            for b in (1, -1):
                pts = [(a * z[swap], b * z[1 - swap]) for z in path]
                if pts[-1][0] != pts[-1][1]:
                    continue
                edges = set()
                for s, t in zip(pts, pts[1:]):
                    u, v = min(s, t)
                    edges.add((v - u, u % 2, "V" if s[0] == t[0] else "H"))
                # The only possible smaller diagonal repeat is (1,1).
                assert any((v, 1 - u, k) not in edges for v, u, k in edges)
                yield (swap, a, b), edges


def alignment(t):
    # A translation maps (v,u) to (v+delta,u+j mod 2). Any positive
    # overlap includes some pair with equal shifted transverse coordinate.
    _, base = next(classes(target))
    best = []
    for symmetry, other in classes(t):
        for delta in sorted({a[0] - b[0] for a in base for b in other}):
            for j in (0, 1):
                z = {(v + delta, (u + j) % 2, k) for v, u, k in other}
                best.append((len(z & base), symmetry, delta, j, z))
    maximum = max(x[0] for x in best)
    winners = [x for x in best if x[0] == maximum]
    overlap, symmetry, delta, j, chosen = winners[0]
    assert overlap == 78 and len(base) == len(chosen) == 81
    assert len(winners) == 2
    assert (symmetry, delta, j) == ((0, 1, 1), -14, 1)
    edges = []
    for v, u, k in sorted(base | chosen):
        edge = (v, u, k)
        key = (
            "common" if edge in base & chosen else "target" if edge in base else "rival"
        )
        edges.append(dict(y_minus_x=v, x_mod_2=u, axis=k, membership=key))
    return edges


def nearest(t):
    vals = []
    for mirror, phase, seq in rotations(target):
        wrong = [k for k in range(p) if seq[k] != t[k]]
        length = max(
            ((b - a - 1) % p for a, b in zip(wrong, wrong[1:] + wrong[:1])), default=p
        )
        vals.append((len(wrong), -length, mirror, phase, seq))
    distance, _, mirror, phase, seq = min(vals)
    return distance, mirror, phase, seq, -min(q[1] for q in vals)


def tables():
    measured = {}
    ids = {}
    traces = {}
    for stage in ("landmark", "follow"):
        z = {r["id"]: r for r in rows(stage + ".csv") if r["period"] == "272"}
        grouped = defaultdict(list)
        for r in rows(stage + "-traces.csv.gz"):
            if r["id"] in z:
                grouped[r["id"]].append(r)
        for i, q in z.items():
            assert i not in measured
            tr = grouped[i]
            assert len(tr) == p
            turns = "".join(q["word"][int(r["read"])] for r in tr)
            measured[i] = (stage, q)
            ids[i] = min(seq for _, _, seq in rotations(turns))
            traces[i] = turns
    assert len(set(ids.values())) == 15 and len(measured) == 39
    target_geom = draw(target)
    rival_geom = draw(traces["10-3"])
    assert target_geom != rival_geom
    ref = traces["10-3"]
    assert (ref * 2).find(traces["15-3"]) == 18
    groups = []
    for i in sorted(measured):
        stage, q = measured[i]
        t = traces[i]
        geom = draw(t)
        assert geom in (target_geom, rival_geom)
        name = "target" if geom == target_geom else "rival"
        assert (q["status"] == "other") == (name == "rival")
        k = min(j for j in ids if ids[j] == ids[i])
        side, offset = next((s, v) for s, v, seq in rotations(traces[k]) if seq == t)
        dist, mirror, phase, _, stretch = nearest(t)
        assert (dist == 0) == (q["status"] == "target")
        groups.append(
            dict(
                id=i,
                stage=stage,
                drawing=name,
                order_representative=k,
                representative_mirror=side,
                representative_phase=offset,
                minimum_mismatches=dist,
                target_mirror=mirror,
                target_phase=phase,
                longest_cyclic_match=stretch,
            )
        )
    assert sum(q["drawing"] == "target" for q in groups) == 19
    for i in ("10-3", "15-3"):
        d, s, phase, aligned, match = nearest(traces[i])
        assert (d, s, match) == (14, 0, 250)
        assert int(measured[i][1]["match"]) == 251
    d, s, phase, aligned, match = nearest(ref)
    assert phase == 198
    turns = [
        dict(
            full_phase=j,
            target_phase=(phase + j) % p,
            trial_10_3=a,
            target=b,
            mismatch=int(a != b),
        )
        for j, (a, b) in enumerate(zip(ref, aligned))
    ]
    q = measured["10-3"][1]
    assert int(q["path"]) == int(q["failed_move"]) - 1 - 251 == int(q["pose"]) - 1
    assert int(q["failed_move"]) < int(q["full"])
    return {
        "orders.csv": groups,
        "edge-classes.csv": alignment(ref),
        "turns.csv": turns,
    }


def verify():
    for name, results in tables().items():
        assert (folder / name).read_text() == formatted(results)
    print(
        "39 periods of 272 turns checked. 15 orders, 2 drawings, 78 of 81 edge classes shared."
    )


if __name__ == "__main__":
    folder.mkdir(exist_ok=True)
    for name, results in tables().items():
        save(folder / name, results)
    verify()
