"""Apply the four registered tests before measuring the final radius."""

from chain import *
from detour import step
import radius


def score(t, u, mask, d):
    f = d.copy()
    tr = home(f)
    require(t + len(tr) == u)
    for name, z, bit in TARGETS:
        if not (mask & bit):
            continue
        a = d.copy()
        old = ring(d, z)
        was = HOME in old
        transitions = []
        for i, (x, y, h, v) in enumerate(tr):
            a[ix(x, y)] = (v + 1) % 10
            if v in (0, 4):
                now = z in ring(a, HOME)
                if now != was:
                    transitions.append((i, now))
                was = now
        require(a == f and was == (z in ring(f, HOME)))
        before = min(map(dist, old))
        n = next(j for j, p in enumerate(old) if dist(p) == before)
        extra = 0
        last_cut = ""
        if HOME in old:
            claim = "hit"
        elif was:
            claim = "next"
        elif not transitions:
            require(old == ring(f, z))
            claim = "untouched"
        else:
            require(transitions)
            last_cut = tr[transitions[-1][0]][:3]
            changed = [
                (j, p) for j, p in enumerate(old[:n]) if step(f, p) != old[j + 1]
            ]
            if dist(last_cut) <= before:
                claim = "cut"
            elif not changed:
                claim = "prefix"
            else:
                claim = "detour"
                for j, p in changed:
                    q = p
                    for k in range(1, 40129):
                        q = step(f, q)
                        if q in old:
                            break
                    require(q in old)
                    if q != old[j + 1]:
                        claim = "open"
                        break
                    extra += k - 1
        if claim == "open":
            from shortcut import bridge

            ok, j, total, skips = bridge(d, f, z)
            require(j == n and skips)
            if ok:
                claim = "shortcut"
                extra = total - n
        # Only now measure the new minimum.
        new = ring(f, z)
        after = min(map(dist, new))
        if claim in ("cut", "prefix", "detour", "shortcut"):
            require(after <= before)
        if claim in ("prefix", "detour", "shortcut"):
            require(new[(n + extra) % len(new)] == old[n])
        yield dict(
            home=t,
            end=u,
            target=name,
            original=before,
            claim=claim,
            cut=last_cut,
            nearest=old[n],
            extra=extra,
            observed=after,
            change=after - before,
            joins=sum(b for _, b in transitions),
            offsets=" ".join(str(j) for j, b in transitions),
        )


def replay(inputs):
    return [row for f in inputs for row in score(*f)]


if __name__ == "__main__":
    for x in replay(frames()):
        print(x)
