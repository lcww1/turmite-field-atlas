"""Emit a finite coloured board with the ant at (0,0) facing north.
Optional exact physical comparisons use a fresh copy of the pinned Golly bridge.
"""

from pathlib import Path
import json, hashlib, sys, csv, gzip
from propose import trace, first, slot, word


def seed(w, shared=False):
    if not w or set(w) - set("LR") or (w * 9)[:9] != word:
        raise ValueError(
            "Expected a nonempty L/R palette starting cyclically with LLRLRRLLL"
        )
    for t, x, y, d, seen, c, field in trace():
        if t == first:
            break
    assert (x, y, d) == (238, -239, 1)
    shown = {
        (-b - 239, a - 238): field[slot(a, b)] % len(w)
        for a in range(142, 252)
        for b in range(-248, 232)
        if field[slot(a, b)] % len(w) and (not shared or field[slot(a, b)] < 7)
    }
    return dict(
        format="turmite-golly-state-v1",
        rule=w,
        step=0,
        head=[0, 0, 0, 1],
        cells=[[a, b, z] for (a, b), z in sorted(shown.items())],
    )


def save(w, path, shared=False):
    state = seed(w, shared)
    raw = (json.dumps(state, separators=(",", ":"), sort_keys=True) + "\n").encode()
    with path.open("xb") as f:
        with gzip.GzipFile(filename="", mode="wb", fileobj=f, mtime=0) as compressed:
            compressed.write(raw)
    return hashlib.sha256(raw).hexdigest()


def check(src, dest, shared=False):
    sys.path.insert(0, str(src.resolve()))
    import bridge

    dest.mkdir()
    with (dest / "engines.txt").open("x") as f:
        for p in [bridge.BGOLLY, bridge.CPU, bridge.__file__, src / "generate_rule.py"]:
            print(
                Path(p).name, hashlib.sha256(Path(p).read_bytes()).hexdigest(), file=f
            )
    with (dest / "golly.csv").open("x", newline="") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(
            "palette sha256_unpacked_seed seed_sites steps x y direction nonzero state_sha256".split()
        )
        for w in [word[:7], word[:8]]:
            digest = save(w, dest / (w + ".json.gz"), shared)
            base = bridge.normalise(seed(w, shared))
            targets = [1, 1809, 19343, 19344, 19345, 80256, 1000000]
            path = dest / w
            result, records = bridge.run_cpu(base, targets, path)
            assert result["status"] == "PASS" and len(records) == len(targets)
            data = {(x, y): c for x, y, c in base["cells"]}
            x = y = h = n = 0
            for t, rec in zip(targets, records):
                while n < t:
                    c = data.get((x, y), 0)
                    if c + 1 == len(w):
                        del data[x, y]
                    else:
                        data[x, y] = c + 1
                    h = (h + (1 if w[c] == "R" else 3)) % 4
                    x += (0, 1, 0, -1)[h]
                    y += (1, 0, -1, 0)[h]
                    n += 1
                if t == 19344:
                    assert (x, y, h) == (6, 6, 0)
                if t == 80256:
                    assert (x, y, h) == (24, 24, 0)
                expected = bridge.normalise(
                    dict(
                        format=bridge.FORMAT,
                        rule=w,
                        step=t,
                        head=[x, y, h, 1],
                        cells=[[i, j, v] for (i, j), v in data.items()],
                    )
                )
                status, golly = bridge.run_golly(base, t, path, label=f"g{t}")
                assert status["status"] == "PASS", status["status"]
                assert (
                    bridge.canonical(expected)
                    == bridge.canonical(golly)
                    == bridge.canonical(rec["state"])
                )
                writer.writerow(
                    [
                        w,
                        digest,
                        len(base["cells"]),
                        t,
                        x,
                        y,
                        h,
                        len(data),
                        bridge.digest(expected),
                    ]
                )
                f.flush()
                print(w, t, x, y, h, len(data), "passed", flush=True)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run with assertions enabled")
    shared = "--shared" in sys.argv
    if shared:
        sys.argv.remove("--shared")
    if len(sys.argv) == 4 and sys.argv[1] == "--check":
        check(Path(sys.argv[2]), Path(sys.argv[3]), shared)
    elif len(sys.argv) == 3:
        print(save(sys.argv[1], Path(sys.argv[2]), shared))
    else:
        raise SystemExit(
            "Use seed.py WORD NEW_FILE.json.gz or seed.py --check BRIDGE_SRC NEW_DIRECTORY"
        )
