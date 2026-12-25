"""Read and verify five saved RLLLLRRRRR forecasts without external libraries."""

from pathlib import Path
from collections import defaultdict
import json
from heapq import heappush, heappop

if not __debug__:
    raise SystemExit("Run without -O")
H = (0, 0, 0)
dx = (0, 1, 0, -1)
dy = (1, 0, -1, 0)
turn = (1, -1, -1, -1, -1, 1, 1, 1, 1, 1)


def cost(v):
    return next(i for i in range(1, 11) if turn[v] != turn[(v + i) % 10])


def successor(p, v):
    x, y, h = p
    a = (h + turn[v]) % 4
    return x + dx[a], y + dy[a], a


def replay(example):
    board = {
        (x - 55, y - 76): int(d)
        for y, row in enumerate(example["board"])
        for x, d in enumerate(row)
    }
    x, y, k = example["A"]
    A = (x, y)
    B = (x - dx[k], y - dy[k])
    P = (x + dx[k], y + dy[k], k)
    Q = (*B, k)
    assert board[A] == board[B]

    def orbit(p):
        r = set()
        a = p
        while a not in r:
            r.add(a)
            a = successor(a, board[a[:2]])
        assert a == p
        return r

    def membership():
        return int(H in orbit(P)) + 2 * int(H in orbit(Q))

    one, two = orbit(P), orbit(Q)
    assert not one & two and not membership()
    sites = defaultdict(list)
    for x, y, h in one | two:
        sites[x, y].append(h)
    traffic = {(x, y): n for x, y, h, n in example["ports"]}
    head = {(x, y): h for x, y, h, n in example["ports"]}
    assert head == {p: (a[0] + 2) % 4 for p, a in sites.items() if len(a) == 1}
    order = sorted(traffic, key=lambda p: (p[1], p[0]))
    visit = max(order, key=traffic.get)
    switch = max(order, key=lambda p: traffic[p] * (60 // cost(board[p])))
    assert [list(visit), list(switch)] == [
        example["first_visit"],
        example["first_switch"],
    ]
    # Dijkstra on (x, y, incoming heading) in the supplied rectangle.
    queue = [(0, H)]
    dist = {H: 0}
    pending = {(*p, h) for p, h in head.items()}
    while pending:
        g, u = heappop(queue)
        if g != dist[u]:
            continue
        pending.discard(u)
        v = board[u[:2]]
        for digit, w in ((v, 0), (int(turn[v] == 1), cost(v))):
            z = successor(u, digit)
            if z[:2] in board and g + w < dist.get(z, float("inf")):
                dist[z] = g + w
                heappush(queue, (g + w, z))

    def effort(p):
        return dist[(*p, head[p])]

    route = {
        "visit": list(min(order, key=lambda p: (effort(p), -traffic[p]))),
        "switch": list(min(order, key=lambda p: (
            effort(p) + cost(board[p]), -traffic[p] * (60 // cost(board[p]))
        ))),
    }
    assert route == example["route"]
    t = example["home"]
    first = {}
    pose = H
    bit = mask = used = gap = closed = 0
    while t < example["end"]:
        x, y, h = pose
        p = (x, y)
        v = board[p]
        if pose == P:
            used |= 1
        if pose == Q:
            used |= 2
        if not bit and p in sites:
            assert head[p] == h
            first.setdefault("visit", [x, y, t, v])
            if v in (0, 4):
                first["switch"] = [x, y, t, v]
                bit = 1 if (*p, (h + 2) % 4) in one else 2
        board[p] = (v + 1) % 10
        if bit and not closed and v in (0, 4):
            new = membership()
            if t == first["switch"][2]:
                assert new & bit
            if mask & bit and not new & bit and not gap:
                gap = t - first["switch"][2]
            mask = new
        pose = successor(pose, v)
        t += 1
        if pose == H:
            if bit and not closed:
                closed = t
                assert not used
            if used in (1, 2):
                assert board[A] != board[B]
                break
            assert board[A] == board[B]
            used = 0
    assert first == example["observed"]
    assert (closed, mask, gap) == (example["close"], example["mask"], example["cut"])
    assert (
        pose == H
        and t == example["end"]
        and used == (1 if example["winner"] == 1 else 2)
    )
    print("Case", example["case"], "from", example["home"])
    print("  route calls", route)
    print("  visit ", visit, "observed", first["visit"])
    print("  switch", switch, "observed", first["switch"])
    print(
        "  cut after " + str(gap) + " moves" if gap else "  connection retained",
        "· solo",
        "PQ"[used - 1],
        "at",
        t,
    )


examples = json.loads(Path(__file__).with_name("cases.json").read_text())
assert [e["case"] for e in examples] == [49, 45, 44, 72, 94]
for example in examples:
    replay(example)
print("All five replays passed.")


def reunion(sample):
    board = {(x - 55, y - 76): int(v)
             for y, row in enumerate(sample["board"]) for x, v in enumerate(row)}
    x, y, k = sample["A"]
    p = (x + dx[k], y + dy[k], k)
    q = (x - dx[k], y - dy[k], k)

    def orbit(z):
        path = set()
        while z not in path:
            path.add(z)
            z = successor(z, board[z[:2]])
        return path

    def state():
        a, b = orbit(p), orbit(q)
        return (int(H in a) + 2 * int(H in b), len(a), len(b), a == b)

    pose = H
    before = state()
    assert before == (0, 20, 24, False)
    events = []
    for t in range(sample["home"], sample["close"]):
        assert t == sample["home"] or pose != H
        v = board[pose[:2]]
        board[pose[:2]] = (v + 1) % 10
        if v in (0, 4):
            after = state()
            if before != after:
                events.append((t, pose, v, after))
            before = after
        pose = successor(pose, v)
    assert pose == H and events == [
        (29830080615843, (4, 25, 1), 0, (2, 20, 400, False)),
        (29830080615846, (3, 23, 2), 0, (3, 420, 420, True)),
        (29830080615849, (1, 22, 3), 4, (0, 56, 56, True)),
    ]
    print("Case 87 passed. Q alone, both, neither, in six moves.")


reunion(json.loads(Path(__file__).with_name("reunion.json").read_text()))
