"""Compare old prefixes using only local walks from switched sites. Standard library."""

from chain import CENTRE, MARK, P, dist, frames, ring, analyse, home, ix, require
import csv
import radius


def earlier():
    with (P / "unresolved.bin").open("rb") as f:
        for t, u, flag in csv.reader((P / "unresolved.csv").open()):
            a = bytearray(f.read(20064))
            require(len(a) == 20064 and max(a) < 10)
            yield int(t), int(u), int(flag), a
        require(f.read(1) == b"")


def step(b, p):
    x, y, h = p
    h = (h + (-1 if radius.left(b[ix(x, y)]) else 1)) % 4
    return x + (h == 1) - (h == 3), y + (h == 0) - (h == 2), h


def test(verbose=True):
    out = []
    for t, u, k, a in [*earlier(), *frames()]:
        single = [(t, u, k, a)]
        for row in radius.explain(single, *analyse(single)):
            if row["certificate"] != "open":
                continue
            b = a.copy()
            home(b)
            z = CENTRE if row["target"] == "centre" else MARK
            old = ring(a, z)
            pos = {p: i for i, p in enumerate(old)}
            first = row["prefix"]
            require(old[first] == row["nearest"])
            total = first
            intervals = []
            for j, p in enumerate(old[:first]):
                if step(a, p) == step(b, p):
                    continue
                q = p
                # Stop on the FIRST old pose encountered. The test is local
                # and need not traverse the new circuit to find its minimum.
                for n in range(1, 40129):
                    q = step(b, q)
                    if q in pos:
                        break
                require(q in pos)
                ok = pos[q] == j + 1
                if ok:
                    x, y, h = p
                    r = p
                    for _ in range(n - 1):
                        r = step(b, r)
                    require(r == (x, y, (h + 2) % 4) and n > 1)
                    total += n - 1
                intervals.append(
                    dict(
                        home=t,
                        target=row["target"],
                        old_index=j,
                        site=p,
                        moves=n,
                        first_old=pos[q],
                        rejoin=q,
                        next_pose=int(ok),
                        old_nearest=old[first],
                        old_index_nearest=first,
                        delta=row["delta"],
                    )
                )
                if not ok:
                    break
            require(intervals)
            ok = all(r["next_pose"] for r in intervals)
            if ok:
                q = z
                for _ in range(total):
                    q = step(b, q)
                require(q == old[first] and row["delta"] <= 0)
            for r in intervals:
                r["new_steps_to_witness"] = total if ok else ""
            out.extend(intervals)
    if verbose:
        print("Local detours", len(out), "at", len({r["home"] for r in out}), "homes.")
        for r in out:
            print(
                r["home"],
                r["old_index"],
                r["first_old"],
                r["moves"],
                r["old_nearest"],
                r["delta"],
            )
    return out


if __name__ == "__main__":
    test()
