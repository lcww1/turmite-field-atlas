"""Area-preserving aggregation at detection. Each output bin is 32×32 physical sites.
Raw intermediate files are unnecessary to re-render the display."""

import numpy as np
import ctypes as C, ctypes.util, struct, hashlib, sys, zlib
from pathlib import Path
import exitproof as e

f = open(sys.argv[1], "rb")
lib = C.CDLL(ctypes.util.find_library("zstd") or "/opt/homebrew/lib/libzstd.dylib")
lib.ZSTD_decompress.argtypes = [C.c_void_p, C.c_size_t, C.c_void_p, C.c_size_t]
lib.ZSTD_decompress.restype = C.c_size_t
hash = hashlib.sha256()


def take(n):
    data = f.read(n)
    assert len(data) == n
    hash.update(data)
    return data


assert take(16) == b"SW12-1 LRRLRLLR\n"
t, depart, x, y, h, l, r, b, u, n = struct.unpack("<QQ7i4xQ", take(56))
assert (t, x, y, h, l, r, b, u) == (e.T, e.x0, e.y0, e.h0, e.lo, e.hi, e.bot, e.top)
take(n)
height, width = u - b + 1, r - l + 1
result = []
for j in range(0, height, 64):
    data = take(int.from_bytes(take(8), "little"))
    rows = min(64, height - j)
    dst = C.create_string_buffer(width * rows)
    assert lib.ZSTD_decompress(dst, len(dst), data, len(data)) == len(dst)
    raw = np.frombuffer(dst, dtype="u1").reshape(rows, width)
    mask = raw != 0
    if j <= y - b < j + rows:
        mask[y - b - j, x - l] = True
    block = np.pad(mask, ((0, (-rows) % 32), (0, (-width) % 32))).reshape(
        (rows + 31) // 32, 32, (width + 31) // 32, 32
    )
    result.append(block.sum(axis=(1, 3), dtype="<u2"))
take(4)
assert f.read() == b"" and hash.hexdigest() == e.raw[2]
img = np.vstack(result)
assert img.sum() == e.A and img.max() <= 1024
z = zlib.compress(img.tobytes(), 9)
(e.D / "occupancy.zlib").write_bytes(z)
print(img.shape, int(img.sum()), len(z))
