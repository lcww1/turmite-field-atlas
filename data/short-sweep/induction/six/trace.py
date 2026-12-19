"""Check the first radius-seven read in both blank traces, including phase."""
import csv
from hashlib import sha256
import json
from pathlib import Path


def check(word):
    x = y = d = 0
    tape, last, path, events, hashes = {}, {}, [], [], []
    for t in range(205):
        cells = sorted(([i, j, c] for (i, j), c in tape.items() if c),
                       key=lambda z: (z[1], z[0]))
        state = dict(format="turmite-golly-state-v1", step=t, head=[x, y, d, 1],
                     rule=word, cells=cells)
        encoded = json.dumps(state, sort_keys=True, separators=(",", ":")) + "\n"
        hashes.append(sha256(encoded.encode()).hexdigest())

        # At rest, right-face charge is supported on the initial right face.
        odd = {(0, -1)}
        for i, j, c in cells:
            if c % 3:
                for u in (i - 1, i):
                    for v in (j - 1, j):
                        if (u + v) % 2:
                            odd.symmetric_difference_update([(u, v)])
        if odd != {((x, y-1), (x-1, y-1), (x-1, y), (x, y))[d]}:
            raise ValueError(f"charge drift at {word} clock {t}")
        z = x, y
        c = tape.get(z, 0)
        if c % 3:
            i = last[z]
            distances = [max(abs(x-a), abs(y-b)) for a, b in path[i:]]
            r = max(distances)
            if r >= 7:
                k = i + distances.index(r)
                events.append([word, i, k, t, t-i, x, y, *path[k], c, r])
        last[z] = t
        path.append(z)
        tape[z] = (c+1) % len(word)
        d = (d + (1 if word[c] == "R" else -1)) % 4
        x += (0, 1, 0, -1)[d]
        y += (1, 0, -1, 0)[d]
    event, = events
    return [*map(str, event), sha256(("\n".join(hashes)+"\n").encode()).hexdigest()]


if __name__ == "__main__":
    with Path(__file__).with_name("first.csv").open() as stream:
        header, *records = csv.reader(stream)
    if records != [check(w) for w in ("LRL", "LRLLRL")]:
        raise ValueError("disagreement with independent state digests")
    print("Two blank traces checked through the first projected radius-seven read")
