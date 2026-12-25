"""Exploratory extension to the three frozen tests, using only the
first old pose encountered after each change. Standard Python."""

from chain import ring, home, frames, dist, require, CENTRE, MARK
from prospective import score
from detour import step


def bridge(d, b, z):
    old = ring(d, z)
    pos = {p: j for j, p in enumerate(old)}
    n = min(range(len(old)), key=lambda j: dist(old[j]))
    # Do not search around the new circuit for a favourable minimum.
    j = t = 0
    skips = []
    while j < n:
        p = old[j]
        if step(b, p) == old[j + 1]:
            j += 1
            t += 1
            continue
        q = p
        for m in range(1, 40129):
            q = step(b, q)
            if q in pos:
                break
        require(q in pos)
        k = pos[q]
        skips.append((j, k, m, p, q))
        if not j < k <= n:
            return False, n, "", skips
        j = k
        t += m
    v = z
    for _ in range(t):
        v = step(b, v)
    require(v == old[n])
    return True, n, t, skips


def explain(inputs):
    for t, u, k, d in inputs:
        for r in score(t, u, k, d):
            if r["claim"] != "open":
                continue
            b = d.copy()
            home(b)
            z = CENTRE if r["target"] == "centre" else MARK
            ok, n, total, skips = bridge(d, b, z)
            require(skips and (not ok or r["change"] <= 0))
            yield dict(
                home=t,
                target=r["target"],
                old_steps=n,
                new_steps=total,
                proof=int(ok),
                runs=str(skips),
                change=r["change"],
            )


if __name__ == "__main__":
    for row in explain(frames()):
        print(row)
