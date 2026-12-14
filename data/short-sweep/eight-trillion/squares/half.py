"""LRRRLR control from the archived rim. No replay of its long blank ancestry."""

from array import array
from pathlib import Path
import gzip, hashlib, mmap

if not __debug__:
    raise RuntimeError("assertions required")


def verify():
    word = "LRRRLR"
    vec = ((0, 1), (1, 0), (0, -1), (-1, 0))
    l, r, b, u = -8560, 8580, -8515, 8516
    L, R, B, U = l - 2, r + 2, b - 2, u + 2
    w = R - L + 1
    size = w * (U - B + 1)

    def index(x, y):
        assert L <= x <= R and B <= y <= U and min(x - l, r - x, y - b, u - y) < 160
        return x - L + w * (y - B)

    def part(x, y):
        if 0 <= x < 4:
            return 0 if y > 0 else 2
        if x > 3 and 3500 <= y < 3504:
            return 1
        if x < 0 and -2400 <= y < -2396:
            return 3
        return -1

    feed = gzip.decompress((Path(__file__).parent / "data/six.rim.gz").read_bytes())
    assert (
        hashlib.sha256(feed).hexdigest()
        == "662479c5109853d4505c8648e2f514c084efa01f1f2d8c24640e3257fcf8865b"
    )
    old = mmap.mmap(-1, size)
    new = mmap.mmap(-1, size)
    seen = mmap.mmap(-1, size)
    count = 0
    for y in range(b, u + 1):
        row = (
            ((l, r - l + 1),) if min(y - b, u - y) < 160 else ((l, 160), (r - 159, 160))
        )
        for x, n in row:
            i = index(x, y)
            old[i : i + n] = feed[count : count + n]
            count += n
    assert count == len(feed) and max(feed) <= len(word)
    # Work in a label convention where zero means no departure, even on the active head.
    # Entrance and exit are first northern arrivals, established separately in the archive.
    x, y, d = 4696, 8516, 0
    assert old[index(x, y)] == 1
    old[index(x, y)] = 0
    pending = array("I")

    def add(i):
        if not seen[i]:
            seen[i] = 1
            pending.append(i)
            new[i] = old[i]

    box = [l, r, b, u]
    tr = []
    changes = []
    gain = 0
    for t in range(273629):
        i = index(x, y)
        add(i)
        s = part(x, y)
        tr.append((x, y, d, s, new[i]))
        if t == 273628:
            break
        if not new[i]:
            gain += 1
        v = max(0, new[i] - 1)
        new[i] = 1 + (v + 1) % 6
        d = (d + (-1 if word[v] == "L" else 1)) % 4
        x += vec[d][0]
        y += vec[d][1]
        if not (box[0] <= x <= box[1] and box[2] <= y <= box[3]):
            assert s == -1 and part(x, y) == -1
            changes.append(d)
            box = [min(box[0], x), max(box[1], x), min(box[2], y), max(box[3], y)]
    assert changes == [3, 2, 1, 0] * 2 and box == [L, R, B, U]
    assert tr[-1] == (4698, 8518, 0, -1, 0) and gain == 136704
    groups = []
    i = 0
    while i < len(tr) - 1:
        x, y, d, s, v = tr[i]
        j = i + 1
        while j < len(tr) - 1 and tr[j][3] == s:
            j += 1
        if s != -1:
            assert d == [3, 0, 1, 2][s]
            assert (x if s in (0, 2) else y) == [3, 3500, 0, -2397][s]
            assert tr[j][:3] == (x + 4 * vec[d][0], y + 4 * vec[d][1], d)
        groups.append((i, j, s))
        i = j
    assert [s for i, j, s in groups if s != -1] == [0, 3, 2, 1] * 2
    assert sum(j - i for i, j, s in groups if s >= 0) == 64
    assert sum(1 for x, y, d, s, v in tr[:-1] if s >= 0 and v == 0) == 32
    direct = len(pending)
    tests = outside = marked = 0
    for i in pending:
        y, x = divmod(i, w)
        x += L
        y += B
        cut = 3500 if x > 3 else -2400
        marked += int(old[i] > 1)
        for xx in (x - 2,) if x < 0 else (x + 2,) if x > 3 else (x - 2, x + 2):
            for yy in (
                (y - 2,) if y < cut else (y + 2,) if y >= cut + 4 else (y - 2, y + 2)
            ):
                tests += 1
                if L <= xx <= R and B <= yy <= U:
                    j = index(xx, yy)
                    add(j)
                    assert old[i] == new[j]
                else:
                    outside += 1
                    assert old[i] == 0
    assert (direct, len(pending), tests, outside) == (204824, 2365561, 2365613, 136740)
    print(
        "LRRRLR",
        len(pending),
        "closed sites",
        tests,
        "images",
        outside,
        "outside",
        marked,
        "nonzero colours",
    )
    # Check representative nonsymmetric placements by literal motion. Initialise
    # only those copies read on this single block. Inactive dependencies were checked above.
    for a, c in [(1, 0), (2, 5), (9, 3)]:
        x = 4696 + 2 * a
        y = 8516 + 2 * c
        d = 0
        time = 0
        made = 0
        observed = {}
        for i, j, s in groups:
            for k in range((1 + a if s in (0, 2) else 1 + c if s in (1, 3) else 1)):
                for t in range(i, j):
                    px, py, h, _, v = tr[t]
                    dx = (
                        (2 * a - 4 * k)
                        if s == 0
                        else (-2 * a + 4 * k)
                        if s == 2
                        else (2 * a if px > 3 else -2 * a)
                    )
                    dy = (
                        (-2 * c + 4 * k)
                        if s == 1
                        else (2 * c - 4 * k)
                        if s == 3
                        else (2 * c if py >= (3500 if px > 3 else -2400) else -2 * c)
                    )
                    assert (x, y, d) == (px + dx, py + dy, h)
                    label = observed.get((x, y), old[index(px, py)])
                    assert label == v
                    made += int(not label)
                    colour = max(0, label - 1)
                    observed[x, y] = 1 + (colour + 1) % len(word)
                    d = (d + (-1 if word[colour] == "L" else 1)) % 4
                    x += vec[d][0]
                    y += vec[d][1]
                    time += 1
        assert (
            (x, y, d) == (4698 + 2 * a, 8518 + 2 * c, 0)
            and time == 273628 + 32 * (a + c)
            and made == 136704 + 16 * (a + c)
        )
        print("stretch", a, c, "moves", time, "first departures", made)
    old.close()
    new.close()
    seen.close()


if __name__ == "__main__":
    verify()
