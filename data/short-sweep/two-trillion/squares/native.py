"""Extract the guarded rim from the original TurmiteCore TMK1 checkpoint."""

from pathlib import Path
import hashlib, json, numpy as np, sys, struct

f = Path(sys.argv[1])
fs = f.open("rb")
head = fs.read(554)
assert struct.unpack("<II", head[:8]) == (0x544D4B01, 396)
d = json.loads(head[8:404])
assert (d["symbolCount"], d["stateCount"]) == (6, 1)
assert [a["writeSymbol"] for a in d["table"]] == [1, 2, 3, 4, 5, 0]
assert [a["action"]["turn"]["_0"] for a in d["table"]] == [3, 1, 1, 1, 3, 1]
assert all(a["nextState"] == 1 for a in d["table"])
s = struct.unpack_from("<QQIIiiBBBIiiBBqqqII6qBiiiiI", head, 404)
assert s == (
    137220849664,
    1048576,
    1,
    0,
    15538,
    46012,
    2,
    1,
    1,
    0,
    0,
    0,
    0,
    1,
    8476606453,
    0,
    0,
    1,
    6,
    0,
    25045857,
    8388139869,
    24849412,
    15082661,
    11780527,
    1,
    -46057,
    -46012,
    46077,
    46013,
    2070329,
)
l, b, r, u, num = s[-5:]
w = r - l + 1
h = u - b + 1
n = 192
A = np.zeros((2 * n, w), dtype="uint8")
B = np.zeros((h - 2 * n, 2 * n), dtype="uint8")
dtype = np.dtype(
    [("x", "<i4"), ("y", "<i4"), ("s", "u1", (64, 64)), ("v", "u1", (64, 8))]
)
hasher = hashlib.sha256(head)
used = 0
for start in range(0, num, 16384):
    raw = fs.read(min(num - start, 16384) * dtype.itemsize)
    hasher.update(raw)
    data = np.frombuffer(raw, dtype=dtype)
    x = data["x"] * 64
    y = data["y"] * 64
    take = (x < l + n) | (y < b + n) | (x + 63 > r - n) | (y + 63 > u - n)
    for block in data[take]:
        x, y = int(block["x"]) * 64, int(block["y"]) * 64
        m = np.unpackbits(block["v"], axis=1, bitorder="little")
        assert np.all((block["s"] == 0) | (m != 0))
        val = block["s"] + m
        for xstart, xend, ystart, yend, target, xbase, ybase in [
            (l, r + 1, b, b + n, A, l, b),
            (l, r + 1, u - n + 1, u + 1, A, l, u - 2 * n + 1),
            (l, l + n, b + n, u - n + 1, B, l, b + n),
            (r - n + 1, r + 1, b + n, u - n + 1, B, r - 2 * n + 1, b + n),
        ]:
            x1 = max(xstart, x)
            x2 = min(xend, x + 64)
            y1 = max(ystart, y)
            y2 = min(yend, y + 64)
            if x1 >= x2 or y1 >= y2:
                continue
            target[y1 - ybase : y2 - ybase, x1 - xbase : x2 - xbase] = val[
                y1 - y : y2 - y, x1 - x : x2 - x
            ]
            used += (y2 - y1) * (x2 - x1)
hasher.update(fs.read())
assert (
    hasher.hexdigest()
    == "347897187d26890eec307f8a31fca0cb8887c6645cc9604dcf4400fb7ed8f616"
)
out = A[:n].tobytes() + B.tobytes() + A[n:].tobytes()
print(
    "Hash verified, byte count",
    len(out),
    "saved tile cells on rim",
    used,
    "rim SHA256",
    hashlib.sha256(out).hexdigest(),
)
Path("checkpoint.rim").write_bytes(out)
