"""Forward read and visited-status proof for the LRRLRLLR exit.
Run from the reserve study. Only --extract requires the original raw snapshot."""

from pathlib import Path
from collections import Counter
import hashlib, csv, sys, math

D = Path("analysis/exit")
w = "LRRLRLLR"
T = 3623952824064
P = 1580
X = (0, 1, 0, -1)
Y = (1, 0, -1, 0)
dx, dy = 8, -8
raw = Path("runs/blocks/LRRLRLLR-19.txt").read_text().splitlines()
tag, *ep = raw[0].split()
clock, A, width, height, x0, y0, h0, lo, hi, bot, top = map(int, ep)
assert (
    tag == "verified_highway"
    and clock == T
    and list(map(int, raw[1].split())) == [P, dx, dy]
)
assert raw[2] == "53996ef0104c73e9abadd6a7ea55c443533cddb7db1170be1a5694abbc58f4e7"
left = hi - 255
upper = bot + 255


def extract(fname):
    import ctypes as c, ctypes.util as lib, zlib, struct

    z = c.CDLL(lib.find_library("zstd") or "/opt/homebrew/lib/libzstd.dylib")
    z.ZSTD_decompress.argtypes = [c.c_void_p, c.c_size_t, c.c_void_p, c.c_size_t]
    z.ZSTD_decompress.restype = c.c_size_t
    file = open(fname, "rb")
    hasher = hashlib.sha256()
    crc = 0

    def read(n):
        nonlocal crc
        a = file.read(n)
        assert len(a) == n
        hasher.update(a)
        crc = zlib.crc32(a, crc)
        return a

    assert read(16) == b"SW12-1 LRRLRLLR\n"
    t, count, x, y, h, l, r, b, u, s = struct.unpack("<QQ7i4xQ", read(56))
    assert (t, x, y, h, l, r, b, u) == (T, x0, y0, h0, lo, hi, bot, top)
    assert read(s).decode() == Path("runs/records/LRRLRLLR.samples").read_text()
    rows = bytearray()
    for v in range(bot, top + 1, 64):
        enc = read(int.from_bytes(read(8), "little"))
        if v <= upper:
            buf = c.create_string_buffer(width * 64)
            assert z.ZSTD_decompress(buf, len(buf), enc, len(enc)) == len(buf)
            for k in range(1, 65):
                rows += buf[k * width - 256 : k * width]
    digest = crc
    assert int.from_bytes(read(4), "little") == digest and file.read() == b""
    assert hasher.hexdigest() == raw[2]
    assert len(rows) == 65536 and max(rows) <= len(w)
    assert count + (rows[(y0 - bot) * 256 + x0 - left] == 0) == A
    (D / "corner.bin").write_bytes(rows)


def certify():
    rows = (D / "corner.bin").read_bytes()

    def old(a, b):
        if a > hi or b < bot:
            return 0
        assert a >= left and b <= upper
        return rows[(b - bot) * 256 + a - left]

    def seen(a, b):
        return bool(old(a, b)) or (a, b) == (x0, y0)

    x, y, h = x0, y0, h0
    visits = set()
    tape = {}
    path = []
    gains = [0]
    for i in range(P):
        visits.add((x, y))
        z = tape.get((x, y), old(x, y) % len(w))
        path.append((x, y, h, z))
        tape[x, y] = (z + 1) % len(w)
        h = (h + (1 if w[z] == "R" else -1)) % 4
        x += X[h]
        y += Y[h]
        gains.append(gains[-1] + int((x, y) not in visits and not seen(x, y)))
    path.append((x, y, h, tape.get((x, y), old(x, y) % len(w))))
    assert (x, y, h) == (x0 + dx, y0 + dy, h0)
    visits.add((x, y))
    assert min(x for x, y in visits) >= left and max(y for x, y in visits) <= upper
    heads = bytes(h for a, b, h, z in path[1:])
    assert (heads * 2).find(heads, 1) == P
    # Compare pre- and post-states at EVERY base point and forward translate.
    xmax = max(hi, max(a for a, b in visits))
    ymin = min(bot, min(b for a, b in visits))
    test = set()
    for a, b in visits:
        while a <= xmax and b >= ymin:
            test.add((a, b))
            ax, by = a + dx, b + dy
            assert old(a, b) % 8 == tape.get((ax, by), old(ax, by) % 8)
            assert seen(a, b) == (seen(ax, by) or (ax, by) in visits)
            a, b = ax, by
    print(
        "Certified",
        len(test),
        "forward sites,",
        len(visits),
        "distinct positions. New sites per period",
        gains[-1],
    )

    def at(t):
        q, r = divmod(t - T, P)
        assert q >= 0
        x, y, h, c = path[r]
        bounds = (lo, hi, bot, top)
        portions = [bounds]
        for copy, end in ((0, P), (q - 1, P), (q, r)):
            if copy < 0 or (q == 0 and end == P):
                continue
            xp, yp, _, _ = zip(*path[: end + 1])
            portions.append(
                (
                    min(xp) + copy * dx,
                    max(xp) + copy * dx,
                    min(yp) + copy * dy,
                    max(yp) + copy * dy,
                )
            )
        lefts, rights, bottoms, tops = zip(*portions)
        l, u, b, v = min(lefts), max(rights), min(bottoms), max(tops)
        return [
            t,
            A + q * gains[-1] + gains[r],
            u - l + 1,
            v - b + 1,
            x + q * dx,
            y + q * dy,
            h,
            l,
            u,
            b,
            v,
        ]

    assert at(T) == list(map(int, ep))
    return at


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    if len(sys.argv) > 1 and sys.argv[1] == "--extract":
        extract(sys.argv[2])
    at = certify()
    for t in (4 * 10**12, 8 * 10**12):
        print(at(t))
