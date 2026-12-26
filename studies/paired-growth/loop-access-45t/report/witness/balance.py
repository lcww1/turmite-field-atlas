"""Necessary closed-walk tests, in residues. Passing does not establish reachability."""

from feeding import *


def faults(f):
    rows = []
    cols = []
    bad = []
    north = Counter()
    for y in reversed(range(-76, 76)):
        east = 0
        total = 0
        for x in reversed(range(-55, 77)):
            c = f[ix(x, y)]
            if (east + north[x] + c * ((x + y) % 2 == 0) + (c in (2, 4))) % 2:
                bad.append((x, y))
            east += c
            north[x] += c
            total += c * (-1 if (x + y) % 2 else 1)
        if total % 10:
            rows.append(y)
    for x in range(-55, 77):
        if sum(f[ix(x, y)] * (-1 if (x + y) % 2 else 1) for y in range(-76, 76)) % 10:
            cols.append(x)
    return rows, cols, bad


def trials():
    for g, m in ((76, 7), (76, 12), (65, 12), (66, 12)):
        patch = (
            EDITS[str(m)]
            if g == 76
            else json.loads((P / f"case-{g}-{m}.json").read_text())
        )
        yield g, m, field(patch=patch, strip=supplied(g)[0])


def check():
    for f in [field(), field(FIRST), (P / "strip-source.bin").read_bytes()]:
        require(not any(faults(f)))
    for g, m, f in trials():
        print(
            "Original modified field",
            g,
            m,
            "row, column, local violations",
            list(map(len, faults(f))),
        )
        path = P / f"balanced-{g}-{m}.json"
        require(path.exists(), "missing", path)
        z = bytearray(len(f))
        for x, y, c in json.loads(path.read_text()):
            require(0 < c < 10 and y >= 0)
            z[ix(x, y)] = z[ix(x, -1 - y)] = c
        require(not any(faults(z)), "conservation", g, m)
        for i in range(m):
            require(home(f) == home(z), "changed read", i)
        require(not any(faults(z)), "endpoint", g, m)
        print("Balanced completion replayed", g, m)


if __name__ == "__main__":
    check()
