from pathlib import Path
import sys, itertools, collections, json

alphabet = "0123456789abcdefghijklmnop"


def lcp(a, b):
    if a == b:
        return len(a)
    lo = 0
    hi = min(len(a), len(b)) + 1
    while hi - lo > 1:
        m = (hi + lo) // 2
        if a[:m] == b[:m]:
            lo = m
        else:
            hi = m
    return lo


def split(a, b, c):
    parts = []
    while a != b:
        k = min(lcp(a, b), lcp(a, c))
        candidates = []
        for d in range(2, min(len(b) - len(a), 2048) + 1, 2):
            motif = b[k : k + d]
            if c[k : k + 2 * d] != motif * 2:
                continue
            if a[k : k + 4] and (
                a[k : k + 4] != b[k + d : k + d + 4]
                or a[k : k + 4] != c[k + 2 * d : k + 2 * d + 4]
            ):
                continue
            match = min(lcp(a[k:], b[k + d :]), lcp(a[k:], c[k + 2 * d :]))
            candidates.append((match, -d, motif))
        if not candidates:
            return
        m, d, r = max(candidates)
        parts.extend([a[:k], r])
        a = a[k:]
        b = b[k - d :]
        c = c[k - 2 * d :]
    if b != c:
        return
    return parts + [a]


def vectors(w, rows, q, dy0):
    h = 1
    dx = [0, 1, 0, -1]
    dy = [1, 0, -1, 0]
    R = q, dy0
    family = []
    for parts in rows:
        for k, part in enumerate(parts):
            x = y = 0
            old = h
            for a in part:
                h = (h + (1 if w[a] == "R" else -1)) % 4
                x += dx[h]
                y += dy[h]
            if k % 2:
                if h != old:
                    return []
                S = R[0] + x, R[1] + y
                family.append(R)
                R = S
    return family if R == (q, dy0) else []


def mine(w, h):
    path = Path("work/sides")
    data = (path / (w + ".bin")).read_bytes()
    starts = [list(map(int, line.split())) for line in open(path / (w + ".txt"))]

    def seg(i):
        return data[starts[i][0] : starts[i + 1][0]]

    def size(i):
        return starts[i + 1][0] - starts[i][0]

    for i in range(190, len(starts) - 36, 7):
        for q in (
            2,
            4,
            6,
            8,
            10,
            12,
            16,
            18,
            20,
            24,
            30,
            32,
            36,
            40,
            42,
            48,
            60,
            64,
            72,
            78,
            90,
            120,
            156,
        ):
            if i + 6 * q >= len(starts):
                break
            dy0 = starts[i + q][2] - starts[i][2]
            if abs(dy0) > q or any(
                size(j + 2 * q) + size(j) != 2 * size(j + q) or size(j + q) <= size(j)
                for j in range(i, i + 3 * q)
            ):
                continue
            rows = [split(seg(j), seg(j + q), seg(j + 2 * q)) for j in range(i, i + q)]
            if not all(rows):
                continue
            if any(
                b"".join(f * (n if k % 2 else 1) for k, f in enumerate(row))
                != seg(i + q * n + j)
                for j, row in enumerate(rows)
                for n in (2, 3, 5, min(32, (len(starts) - i - 1) // q - 1))
            ):
                continue
            fan = vectors(w, rows, q, dy0)
            if not fan:
                continue
            ex = dict(
                word=w,
                north_in_frame=h,
                first=starts[i],
                delta=[q, dy0],
                rows=[["".join(alphabet[k] for k in v) for v in row] for row in rows],
            )
            Path("work/poly2/" + w + ".json").write_text(
                json.dumps(ex, indent=2) + "\n"
            )
            return i + 1, q, " ".join(f"{a}/{b}" for a, b in sorted(set(fan))), len(fan)
    return ("none",)


if __name__ == "__main__":
    for line in open(sys.argv[1]):
        w, h, _ = line.split()
        print(w, *mine(w, int(h)), flush=True)
