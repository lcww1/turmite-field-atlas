"""Lossless packing of the exact outer cells by interleaving coordinate bits."""

import numpy as np
import io, gzip, lzma


def spread(x):
    for n, mask in [(8, 0x00FF00FF), (4, 0x0F0F0F0F), (2, 0x33333333), (1, 0x55555555)]:
        x = (x | (x << n)) & mask
    return x


def collect(x):
    x = x & 0x55555555
    for n, mask in [(1, 0x33333333), (2, 0x0F0F0F0F), (4, 0x00FF00FF), (8, 0xFFFF)]:
        x = (x | (x >> n)) & mask
    return x.astype("int64") - 32768


def unpack(data):
    keys = np.frombuffer(lzma.decompress(data), "<u4").cumsum(dtype="uint32")
    assert (keys[1:] > keys[:-1]).all()
    return np.column_stack((collect(keys), collect(keys >> 1)))


def pack(raw):
    pos = np.loadtxt(io.BytesIO(raw), dtype="int32")
    assert np.max(pos) <= 32767 and np.min(pos) >= -32768
    x, y = (pos + 32768).astype("uint32").T
    codes = spread(x) | (spread(y) << 1)
    order = codes.argsort()
    delta = np.diff(codes[order], prepend=np.uint32(0))
    data = lzma.compress(delta.astype("<u4").tobytes(), preset=2)
    assert np.array_equal(pos[order], unpack(data))
    return data


def epsilon(xy):
    x, y = (xy - xy.mean(axis=0)).T
    radius = np.hypot(x, y)
    theta = np.arctan2(y, x)
    filt = radius > 0
    f = np.column_stack(
        [np.ones(len(x))]
        + [v(k * theta) for k in range(1, 9) for v in (np.cos, np.sin)]
    )[filt]
    gram = f.T @ f + np.diag([0] + [len(x) * 5e-7] * 16)
    score = np.linalg.solve(gram, f.T @ radius[filt])
    return float(np.hypot(score[7], score[8]) / radius.mean())


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    from pathlib import Path

    for p in sorted(Path("analysis/checks").glob("*T/*/outer.txt.gz")):
        out = p.with_name("outer.xz")
        assert not out.exists()
        out.write_bytes(pack(gzip.decompress(p.read_bytes())))
        print(p, p.stat().st_size, out.stat().st_size, flush=True)
        p.unlink()
