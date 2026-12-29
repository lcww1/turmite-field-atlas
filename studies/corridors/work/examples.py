from pathlib import Path
import subprocess, os, json, sys

root = Path(__file__).resolve().parents[1]


def raw(s):
    return subprocess.check_output(["zstd", "-qdc", str(root / "data" / (s + ".zst"))])


def ideal(x, y):
    if x >= 0:
        return 0
    if x == -1:
        return 0 if y < 0 else 2 if y == 1 else 1
    if y < 0:
        return 1 if x == -2 else 2
    return 1 if x + y == -2 else 3 if x + y == 0 else 2


def replay():
    a, b = [raw("north" + k) for k in "AB"]
    R = 1876
    W = 2 * R + 1
    for g, r in [(a, 1874), (b, 1875)]:
        assert len(g) == W * W + 7560
        for y in range(-r, r + 1):
            line = g[(y + R) * W + R - r : (y + R) * W + R + 1 + r]
            assert line == bytes(ideal(x, y) for x in range(-r, r + 1))
    assert a[(1875 + R) * W + R - 1872] == 3 and b[(1875 + R) * W + R - 1872] == 2
    for k, (g, length) in enumerate([(a, 7522), (b, 7526)]):
        tape = {(x, y): g[W * W + 2 * y - x] for y in range(3780) for x in (0, -1)}
        for (x, y), c in tape.items():
            if y <= R:
                assert c == g[W * (y + R) + R + x]
        p = (0, 0)
        h = 1
        for i in range(length + 2):
            c = tape.get(p, 0)
            if i in [0, 7522 if k else 3752, length, length + 1]:
                lab = {
                    0: "start",
                    7522 if k else 3752: "tip",
                    length: "join",
                    length + 1: "end",
                }[i]
                state = dict(
                    format="turmite-golly-state-v1",
                    rule="LRRRLLR",
                    head=[*p, h, 1],
                    step=i,
                    cells=[[*q, v] for q, v in sorted(tape.items()) if v],
                )
                path = root / "validation" / ("case_%02d" % k) / (lab + ".json")
                payload = json.dumps(state, separators=(",", ":"))
                if "--make" in sys.argv:
                    path.parent.mkdir(exist_ok=True, parents=True)
                    path.write_text(payload)
                assert path.read_text() == payload
            if i > length:
                break
            assert p in tape
            assert ("LRRRLLR"[c] == "LLRR"[i % 4]) == (i < length)
            if i == length:
                print("North", 9259 + k, "stops", i, p, "NESW"[h], c)
            tape[p] = (c + 1) % 7
            h = (h + (1 if "LRRRLLR"[c] == "R" else -1)) % 4
            p = (p[0] + [0, 1, 0, -1][h], p[1] + [1, 0, -1, 0][h])


if __name__ == "__main__":
    replay()
