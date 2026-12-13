"""Check phase, read counts, first cell visits and finite Golly state hashes."""

from pathlib import Path
from collections import defaultdict
import csv, json, hashlib


def same_hash(z):
    return hashlib.sha256(
        (
            json.dumps(z, sort_keys=True, separators=(",", ":"), ensure_ascii=True)
            + "\n"
        ).encode()
    ).hexdigest()


def evidence(w, folder):
    meta = (folder / (w + ".row")).read_text().strip().split(",")
    assert meta[0] == w
    p, dx, dy, path, pose, start, witness = map(int, meta[1:])
    assert 0 < path <= pose <= start <= witness and (dx or dy)
    phases = [
        list(map(int, r)) for r in list(csv.reader((folder / (w + ".csv")).open()))[1:]
    ]
    assert len(phases) == p

    def sample(i):
        q, k = divmod(i, p)
        j, x, y, h, c = phases[k]
        assert k == j and 0 <= c < len(w)
        return x + q * dx, y + q * dy, h, c

    seq = "".join(str(q[3]) for q in phases)
    assert seq not in (seq + seq)[1:-1]
    directional = []
    dist = dx * dx + dy * dy
    classes = defaultdict(list)
    for k in range(p):
        x, y, h, c = sample(k)
        X, Y, H, C = sample(k + 1)
        directional.append(w[c])
        assert (
            (h + (1 if w[c] == "R" else -1)) % 4 == H
            and X == x + (0, 1, 0, -1)[H]
            and Y == y + (1, 0, -1, 0)[H]
        )
        u = x * dx + y * dy
        classes[x * dy - y * dx, u % dist].append((u // dist, k, c))
    longest = 0
    for items in classes.values():
        a, b = min(items)[0], max(items)[0]
        longest = max(longest, len(items))
        for j in range(a, b + 1):
            visits = sorted((j - i, r, c) for i, r, c in items if i <= j)
            initial = visits[0][2]
            assert j < b or initial == 0
            assert all((initial + q) % len(w) == v[2] for q, v in enumerate(visits))
    status = (folder / (w + ".proof")).read_text().strip().split(",")
    assert status[0] == w and int(status[3]) == len(classes)
    base = folder / "golly" / w
    seed = json.loads((base / "seed.json").read_text())
    rec = {int(q["offset"]): q for q in csv.DictReader((base / "matched.csv").open())}
    assert seed["step"] == start and seed["rule"] == w and max(rec) == 8 * p
    cells = {(x, y): v for x, y, v in seed["cells"]}
    for i in range(8 * p + 1):
        x, y, h, c = sample(i)
        assert cells.get((x, y), 0) == c
        if i in rec:
            assert int(rec[i]["moves"]) == start + i
            values = sorted(
                ([u, v, a] for (u, v), a in cells.items() if a),
                key=lambda a: (a[1], a[0]),
            )
            z = dict(
                format=seed["format"],
                rule=w,
                step=start + i,
                head=[x, y, h, 1],
                cells=values,
            )
            assert same_hash(z) == rec[i]["state_sha256"]
        cells[x, y] = (c + 1) % len(w)
    print(
        w, p, dx, dy, "gain", len(classes), "longest", longest, "Golly states", len(rec)
    )


if __name__ == "__main__":
    for row in sorted(Path("analysis/late").glob("*.row")):
        evidence(row.stem, row.parent)
