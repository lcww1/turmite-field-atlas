"""Check the deadline on every qualifying post-trip route in the saved trace."""

from chain import *

W = (1, 0, 3)
E = (1, 0, 1)


def right(x):
    return x == 0 or x >= 5


def rem(x):
    return 1 if x == 0 else 11 - x


def fuel(h, e):
    require(right(e))
    return rem(e) + (5 - h if not right(h) else 4 * int(rem(e) > rem(h)))


def run(boards, e, s):
    out = []
    bytime = {t: f for t, u, mask, f in boards}
    for name, target, mask in TARGETS:
        data = {r["home"]: r for r in e if r["target"] == name}
        for t, r in data.items():
            if r["next_home"]:
                continue
            f = bytime[t].copy()
            home(f)
            path = ring(f, target)
            if W not in path or not right(f[ix(1, 0)]):
                continue

            def pair():
                return f[ix(0, 0)], f[ix(1, 0)]

            h, d = pair()
            top = fuel(h, d)
            base = r["end"]
            u = base
            lengths = []
            ranks = []
            pairs = []
            east = []
            for j in range(1, top + 1):
                require(ring(f, target) == path and HOME not in path)
                ranks.append(fuel(*pair()))
                require(ranks[-1] >= 1 and (len(ranks) < 2 or ranks[-2] > ranks[-1]))
                pairs.append("".join(map(str, pair())))
                if u in bytime:
                    require(f == bytime[u], u)
                b = f.copy()
                trip = home(b)
                lengths.append(len(trip))
                east += [
                    "".join(str(c) for x, y, h0, c in trip if (x, y) == (1, 0)) or "-"
                ]
                for k, (x, y, direction, c) in enumerate(trip):
                    require(f[ix(x, y)] == c)
                    f[ix(x, y)] = (c + 1) % 10
                    if c not in (0, 4):
                        continue
                    nxt = ring(f, target)
                    if HOME in nxt:
                        break
                    require(nxt == path, "memory", u, k)
                else:
                    require(b == f)
                    u += len(trip)
                    continue
                require(u in data and data[u]["joins"] and not data[u]["physical"])
                edits = [a for a in s if a["target"] == name and a["home"] == u]
                require(edits[0]["clock"] == u + k and edits[0]["event"] == "join")
                next_time = u + len(trip)
                live = int(HOME in ring(b, target))
                require(live == data[u]["next_home"])
                first = ""
                if live:
                    require(bytime[next_time] == b)
                    first = next_time + data[next_time]["entry"]
                out.append(
                    dict(
                        target=name,
                        departure=t,
                        cut=r["last_cut"],
                        start=base,
                        initial=pairs[0],
                        limit=top,
                        trip=j,
                        opening=u + k,
                        delay=u + k - base,
                        pose=(x, y, direction),
                        read=c,
                        home=u,
                        offset=k,
                        retained=live,
                        arrival=first,
                        route=len(path),
                        via=path.index(W),
                        pairs=" ".join(pairs),
                        countdown=" ".join(map(str, ranks)),
                        reads=" ".join(east),
                        lengths=" ".join(map(str, lengths)),
                        events=" ".join(f"{v['event']}@{v['offset']}" for v in edits),
                        first_loss=next(
                            (v["site"] for v in edits if v["event"] == "cut"), ""
                        ),
                    )
                )
                break
            else:
                require(False, "deadline", t)
    return out


def check():
    boards = list(frames())
    e, s = analyse(boards)
    rows = run(boards, e, s)
    if (P / "reconnect.csv").exists():
        require(
            list(csv.DictReader((P / "reconnect.csv").open()))
            == [{k: str(v) for k, v in r.items()} for r in rows]
        )
    for r in rows:
        print(
            r["target"],
            r["start"],
            r["initial"],
            r["trip"],
            "of",
            r["limit"],
            r["delay"],
            "moves",
            r["events"],
            "arrival",
            r["arrival"] or "cut",
        )


if __name__ == "__main__":
    check()
