"""Verify archived small controls against Golly 5.0 and independently count their writes."""

from pathlib import Path
import csv, hashlib, json, sys
from crossing import DATA, save, D

if len(sys.argv) > 1:
    sys.path.insert(0, str(Path(sys.argv[1]).resolve() / "src"))
    import bridge

    out = Path(sys.argv[2]).resolve()
    out.mkdir(exist_ok=False)
else:
    bridge = None
    published = {
        (q["word"], int(q["t"])): q for q in csv.DictReader(open(DATA / "golly.csv"))
    }
records = []
for w, s, entry, end in [("LRRLLRR", 21, 4175, 4241), ("LRRLLL", 29, 433104, 433182)]:
    g = {}
    x = y = h = 0
    l = r = u = b = 0
    poses = {}
    targets = {entry - 2, entry, end}
    if w == "LRRLLRR":
        targets.update(range(entry, end + 1))
    events = []
    for t in range(end + 1):
        l = min(l, x)
        r = max(r, x)
        b = min(b, y)
        u = max(u, y)
        side = 1 + max(r - l, u - b)
        if side not in poses:
            poses[side] = t
            if side == s - 1:
                targets.add(t)
        if t in targets:
            cells = sorted(
                ([a, b, c] for (a, b), c in g.items() if c), key=lambda p: (p[1], p[0])
            )
            state = dict(
                format="turmite-golly-state-v1",
                rule=w,
                step=t,
                head=[x, y, h, 1],
                cells=cells,
            )
            digest = hashlib.sha256(
                (
                    json.dumps(state, sort_keys=True, separators=(",", ":")) + "\n"
                ).encode()
            ).hexdigest()
            if bridge is not None:
                report, actual = bridge.run_golly(bridge.blank(w), t, out / f"{w}-{t}")
                assert (
                    report["status"] == "PASS"
                    and bridge.compare(state, actual)["status"] == "PASS"
                    and digest == bridge.digest(actual)
                )
            else:
                assert published[w, t]["sha256"] == digest
            records.append(
                dict(word=w, t=t, x=x, y=y, heading=h, sha256=digest, version="5.0")
            )
        if t == end:
            break
        c = g.get((x, y), 0)
        events.append((x, y, c))
        g[x, y] = (c + 1) % len(w)
        h = (h + (1 if w[c] == "R" else -1)) % 4
        x += D[h][0]
        y += D[h][1]
    assert (poses[s], poses[s + 1]) == (entry, end)
    used = {v[:2] for v in events[entry:end]}
    writes = [j for j in range(poses[s - 1], entry) if events[j][:2] in used]
    assert len(used) == end - entry - 1 and writes == [poses[s - 1], entry - 2]
    print(
        w,
        "previous, entry, end",
        poses[s - 1],
        entry,
        end,
        "observed windows",
        len(targets),
    )
save(DATA / "golly.csv", records, bridge is None)
