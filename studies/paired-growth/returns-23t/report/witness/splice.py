"""Exact projected connectivity by successor swaps. No inferred trajectory edits."""

from marker import HOME, MARK, CENTRE, route, home, require, P, ix
import csv


def twin(p):
    return (*p[:2], p[2] ^ 2)


def ring(nxt, start=HOME):
    out = [start]
    q = nxt[start][0]
    while q != start:
        out.append(q)
        require(len(out) <= len(nxt))
        q = nxt[q][0]
    return out


def distance(nxt, z):
    return sum(nxt[p][1] for p in z)


def compressed(field, keep):
    left = set(keep)
    edges = {}
    while left:
        seq = route(field, min(left))
        ids = [j for j, p in enumerate(seq) if p in keep]
        require(ids[0] == 0)
        for a, b in zip(ids, ids[1:] + [len(seq)]):
            p = seq[a]
            edges[p] = seq[b % len(seq)], b - a
            left.remove(p)
    require(set(edges) == set(q for q, d in edges.values()) == keep)
    return edges


def swap(nxt, p):
    q = twin(p)
    nxt[p], nxt[q] = nxt[q], nxt[p]


def bridge(edges, edits, MARK, enumerate_paths=False):
    """Final loops are vertices. A reversible switch between two loops is one edge."""
    from collections import deque

    comp = {}
    lengths = {}
    for start in sorted(edges):
        if start in comp:
            continue
        ps = ring(edges, start)
        lengths[start] = distance(edges, ps)
        for p in ps:
            comp[p] = start
    src, dst = comp[HOME], comp[MARK]
    adj = {v: [] for v in lengths}
    for p in edits.values():
        a, b = comp[p], comp[twin(p)]
        if a != b:
            adj[a].append((b, p))
            adj[b].append((a, p))
    layer = {src: 0}
    count = {src: 1}
    queue = deque([src])
    sample = {src: []}
    routes = {src: [lengths[src]]}
    pred = {v: [] for v in lengths}
    while queue:
        v = queue.popleft()
        for q, p in adj[v]:
            if q not in layer:
                layer[q] = layer[v] + 1
                count[q] = 0
                sample[q] = sample[v] + [p]
                routes[q] = routes[v] + [lengths[q]]
                queue.append(q)
            if layer[q] == layer[v] + 1:
                count[q] += count[v]
                pred[q].append((v, p))
    if dst not in layer:
        return None, 0, [], [], []

    def all_paths(q):
        if q == src:
            yield []
        for v, p in pred[q]:
            for path in all_paths(v):
                yield path + [p]

    return (
        layer[dst],
        count[dst],
        sample[dst],
        routes[dst],
        list(all_paths(dst)) if enumerate_paths else [],
    )


def continuous(after, later, MARK):
    """Exact minimum omissions to keep the original opening at every later write.
    Contract a switch pair once processed. There are no more writes at either end.
    State labels 0 and 1 mark home and marker, always retained as separate sentinels.
    """
    remaining = after.copy()
    nodes = [q for p in reversed(later) for q in (p, twin(p))]
    for p in later:
        swap(remaining, p)
    labels = {q: i for i, q in enumerate(nodes, 2)}
    tags = {HOME: 0, MARK: 1}

    def next_id(q):
        q = remaining[q][0]
        while q not in tags and q not in labels:
            q = remaining[q][0]
        return tags[q] if q in tags else labels[q]

    perm = tuple(
        [labels.get(p, next_id(p)) for p in [HOME, MARK]] + [next_id(q) for q in nodes]
    )
    require(sorted(perm) == list(range(len(perm))))

    def connected(state):
        nxt = state[0]
        while nxt > 1:
            nxt = state[nxt]
        return nxt == 1

    require(connected(perm))
    # A feasible all-time trajectory projected onto still-unprocessed ports.
    states = {perm: (0, 1, [])}
    widths = [1]
    for p in later:
        layer = {}
        for s, (cost, count, selected) in states.items():
            n = len(s) - 2
            prefix = list(s[:n])
            for skip in (0, 1):
                new = prefix.copy()
                l, r = s[-2:] if skip else s[-2:][::-1]
                for i, j in enumerate(prefix):
                    while j >= n:
                        j = l if j == n else r
                    new[i] = j
                if not connected(new):
                    continue
                key = tuple(new)
                old = layer.get(key)
                if not old or cost + skip < old[0]:
                    layer[key] = (
                        cost + skip,
                        count,
                        selected + [p] if skip else selected,
                    )
                elif cost + skip == old[0]:
                    layer[key] = (old[0], old[1] + count, old[2])
        states = layer
        widths.append(len(states))
        require(len(states) < 400000, "states", len(states))
    k, n, path = states[(1, 0)]
    require(len(states) == 1 and k == len(path))
    return k, n, path, max(widths)


def later_paths(after, ordered, start, field, MARK):
    # Work backwards through the residual switches. A shortest path
    # supplies a lower bound and explicit minimisers for final connectivity.
    distance_, n, example, via, paths = bridge(
        after, {p[:2]: p for i, p, c in ordered if i > start}, MARK, True
    )
    require(n > 0 and n == len(paths))
    sustained = []
    later = [p for i, p, c in ordered if i > start]
    for path in paths:
        saved = set(path)
        g = after.copy()
        for p in saved:
            swap(g, p)
        require(MARK in ring(g))
        d = field.copy()
        for p in saved:
            k = ix(*p[:2])
            d[k] = (d[k] - 1) % 10
        require(MARK in route(d))
        for p in reversed(later):
            if p not in saved:
                swap(g, p)
            if MARK not in ring(g):
                break
        else:
            sustained.append(path)
    if distance_ == 0 and sustained:
        best, number, proof, width = 0, 1, [], 1
    else:
        best, number, proof, width = continuous(after, later, MARK)
    require(
        best >= distance_ and (number if best == distance_ else 0) == len(sustained)
    )
    restored = field.copy()
    for p in proof:
        j = ix(*p[:2])
        restored[j] = (restored[j] - 1) % 10
    require(MARK in route(restored))
    for p in reversed(later):
        if p not in proof:
            j = ix(*p[:2])
            restored[j] = (restored[j] - 1) % 10
        require(MARK in route(restored))
    essential = set.intersection(*(set(a) for a in paths))
    return dict(
        later=len(later),
        minimum=distance_,
        ways=n,
        continuous=len(sustained),
        best=best,
        number=number,
        width=width,
        plan=proof,
        necessary=sorted(essential),
        example=(sustained or paths)[0],
    )


def check(clock, field, MARK=MARK, verify=True):
    end = field.copy()
    moves = home(end)
    actual = [r[:3] for r in moves]
    require(actual == route(field))
    switches = [(k, r[:3], r[3]) for k, r in enumerate(moves) if r[3] in (0, 4)]
    require(len(switches) == len({p[:2] for k, p, c in switches}))
    edits = {p[:2]: p for k, p, c in switches}
    keep = (
        {MARK, CENTRE, HOME}
        | {p for _, p, _ in switches}
        | {twin(p) for _, p, _ in switches}
    )
    nxt = compressed(field, keep)
    initial = nxt.copy()
    marked = ring(nxt)
    f = field.copy()
    change = []
    for i, p, c in switches:
        other = twin(p)
        where = {q: j for j, q in enumerate(marked)}
        before = MARK in where
        touch = sum(q in where for q in (p, other))
        prediction = before
        reason = ["outside", "join", "split"][touch]
        a = b = m = ""
        if touch == 2:
            a, b = sorted((where[p], where[other]))
            m = where.get(MARK, "")
            prediction = before and not (a < m <= b)
        elif touch == 1 and not before:
            q = other if p in where else p
            prediction = MARK in ring(nxt, q)
        size = distance(nxt, marked)
        swap(nxt, p)
        marked = ring(nxt)
        require(prediction == (MARK in marked))
        # Non-switch writes can be skipped for frozen routing only.
        f[ix(*p[:2])] = c + 1
        if verify:
            direct = route(f)
            require([z for z in direct if z in keep] == marked)
            require(len(direct) == distance(nxt, marked))
        if prediction != before:
            off = distance(nxt, marked[: marked.index(MARK)]) if prediction else ""
            change.append(
                dict(
                    target=MARK,
                    home=clock,
                    clock=clock + i,
                    pose=p,
                    read=c,
                    action=reason,
                    before=size,
                    after=distance(nxt, marked),
                    first=a,
                    marker=m,
                    second=b,
                    offset=off,
                    physical=int(MARK in actual),
                    survives="",
                    duration="",
                )
            )
    for j, row in enumerate(change):
        if row["action"] == "join":
            row["survives"] = int(j + 1 == len(change))
            row["duration"] = (
                change[j + 1]["clock"] - row["clock"] if j + 1 < len(change) else ""
            )
    final = route(end)
    require(
        marked == [p for p in final if p in keep]
        and len(final) == distance(nxt, marked)
    )
    require(nxt == compressed(end, keep))
    for _, p, _ in reversed(switches):
        swap(initial, p)
    require(initial == nxt)

    # Removing a switch means changing a routing choice on a copy of the
    # final field. It never changes the measured writes or the measured walk.
    def survives(skip):
        for p in skip:
            swap(nxt, p)
        yes = MARK in ring(nxt)
        for p in skip:
            swap(nxt, p)
        return yes

    single = []
    paired = []
    for _, p, _ in switches:
        if survives([p]):
            single.append(p)
        x, y, h = p
        if y >= 0:
            q = edits[(x, -1 - y)]
            if survives([p, q]):
                paired.append(p)
    minimum, ways, example, path, _ = bridge(nxt, edits, MARK)
    for row in change:
        if row["action"] == "join":
            row.update(later_paths(nxt, switches, row["clock"] - clock, end, MARK))
    if ways:
        require(survives(example))
    summary = dict(
        target=MARK,
        minimum=minimum,
        ways=ways,
        example=example,
        components=path,
        home=clock,
        moves=len(actual),
        switches=len(switches),
        vertices=len(keep),
        physical=int(MARK in actual),
        next_target=int(MARK in final),
        next_centre=int(CENTRE in final),
        openings=sum(r["action"] == "join" for r in change),
        single=len(single),
        paired=len(paired),
        single_sites=single,
        paired_upper=paired,
    )
    return summary, change


def boards(name):
    clocks = list(map(int, (P / (name + ".txt")).read_text().split()))
    raw = (
        P / (("guard-boards" if name == "guard-clocks" else name) + ".bin")
    ).read_bytes()
    require(len(raw) == len(clocks) * 20064)
    for i, t in enumerate(clocks):
        yield t, bytearray(raw[i * 20064 : (i + 1) * 20064])


def rows():
    import return_marker

    for t, f in boards("inner"):
        if t == return_marker.START:
            require(f == return_marker.prior()[1])
        yield check(t, f)
    for t, f in boards("prior-centre"):
        yield check(t, f, CENTRE)
    for name in ["prior-guards", "guard-clocks"]:
        for t, f in boards(name):
            if name != "guard-clocks" or t not in dict(boards("inner")):
                yield check(t, f)
    for t, f in boards("centre-windows"):
        yield check(t, f, CENTRE)
    for t, f in boards("release"):
        yield check(t, f, (42, 2, 2 if t == 22399200308000 else 0))


if __name__ == "__main__":
    for summary, changes in rows():
        print(summary)
        for c in changes:
            print(c)
