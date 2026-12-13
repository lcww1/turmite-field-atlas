"""Two short blank-start reproductions in Tim McNamara's R-first convention."""


def replay(word):
    grid = {}
    x = y = h = west = east = south = north = 0
    steps = []
    first = {}
    while len(steps) < 5000:
        side = max(east - west, north - south) + 1
        first.setdefault(side, len(steps))
        if side == 22:
            break
        old = grid.get((x, y), 0)
        steps.append(((x, y), old, word[old]))
        grid[x, y] = (old + 1) % len(word)
        h = (h + (1 if word[old] == "R" else -1)) % 4
        x += (0, 1, 0, -1)[h]
        y += (1, 0, -1, 0)[h]
        west, east = min(west, x), max(east, x)
        south, north = min(south, y), max(north, y)
    prior, start, end = (first[k] for k in (20, 21, 22))
    path = steps[start:end]
    sites = {p for p, _, _ in path}
    writes = [(i, steps[i][0]) for i in range(prior, start) if steps[i][0] in sites]
    turns = "".join(v for _, _, v in path)
    reads = "".join(str(c) for _, c, _ in path)
    if turns != "RRLL" * 6 + "RRRL" + "LRRL" * 9 + "LR" or len(sites) != 65:
        raise ValueError("turns or footprint")
    exact = reads == "0021" + "0011" * 5 + "0002" + "1001" * 9 + "10"
    print(
        word,
        "T(20,21,22)",
        (prior, start, end),
        "gap",
        end - start,
        "first reads",
        reads[:8],
        "writes",
        len(writes),
        "distinct",
        len({p for _, p in writes}),
    )
    if exact and ([i for i, p in writes] != [prior, start - 2] or len({p for _, p in writes}) != 2):
        raise ValueError("write times")
    return (prior, start, end, exact, len(writes))


for word, expected in [
    ("RLLRRLL", (4075, 4175, 4241, True, 2)),
    ("RLLRRLLRR", (3545, 4881, 4947, False, 30)),
]:
    if replay(word) != expected:
        raise ValueError(word)
