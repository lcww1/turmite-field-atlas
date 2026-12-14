"""Reconstruct each recorded Golly/CPU comparison digest without external dependencies."""

import csv, hashlib, json
from pathlib import Path
from example import states, verify, construct

base = Path(__file__).resolve().parent


def digest(state):
    state["cells"].sort(key=lambda v: (v[1], v[0]))
    return hashlib.sha256(
        (json.dumps(state, sort_keys=True, separators=(",", ":")) + "\n").encode(
            "ascii"
        )
    ).hexdigest()


def check():
    verify()
    with (base / "states.csv").open() as f:
        tab = list(csv.DictReader(f))
    assert len(tab) == 96
    seen = set()
    for line in (base / "lean-turns.txt").read_text().splitlines():
        m, t = line.split()
        k = int(m)
        seen.add(k)
        assert t == construct(k)
        sub = [r for r in tab if r["k"] == m]
        picks = [int(r["step"]) for r in sub]
        assert len(set(picks)) == 12 and max(picks) == 5 * len(t)
        grouped = list(states(k, picks))
        assert len(grouped) == len(sub)
        for r, (s, _) in zip(sub, grouped):
            assert r["state_sha256"] == digest(s)
            assert (
                list(map(int, (r["east"], r["north"], r["heading"]))) == s["head"][:3]
            )
            assert int(r["period"]) == len(t) and r["word"] == s["rule"]
    assert seen == {0, 1, 2, 3, 4, 8, 16, 64}
    print("All eight route strings and 96 physical-state digests matched.")


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    check()
