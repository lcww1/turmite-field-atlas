"""Replay the five 100,000-step reference states. No visited history is inferred."""
import csv
from hashlib import sha256
import json
from pathlib import Path


def verify():
    words = {"LRLRRR", "LLLLLRLL", "LLLLRLLL", "LRRRLLLR", "LLRRLRLL"}
    with Path(__file__).with_name("endpoints.csv").open(newline="") as f:
        for row in csv.DictReader(f):
            w = row["rule"]
            words.remove(w)
            x = y = d = 0
            grid = {}
            for _ in range(100000):
                c = grid.get((x, y), 0)
                d = (d + (1 if w[c] == "R" else -1)) % 4
                grid[x, y] = (c + 1) % len(w)
                x += (0, 1, 0, -1)[d]
                y += (1, 0, -1, 0)[d]
            cells = sorted(([i, j, c] for (i, j), c in grid.items() if c), key=lambda a: (a[1], a[0]))
            state = dict(format="turmite-golly-state-v1", rule=w, step=100000, head=[x, y, d, 1], cells=cells)
            text = json.dumps(state, sort_keys=True, separators=(",", ":")) + "\n"
            if [x, y, d, 1, len(cells)] != [int(row[k]) for k in ("x", "y", "direction", "internal_state", "nonzero")]:
                raise ValueError(w)
            if sha256(text.encode()).hexdigest() != row["state_sha256"]:
                raise ValueError(w)
    if words:
        raise ValueError(words)
    print("Five complete endpoint digests matched at 100,000 moves.")


if __name__ == "__main__":
    verify()
