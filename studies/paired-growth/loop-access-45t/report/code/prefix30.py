"""Post-run diagnostic. Certify visits on the unchanged home orbit by occurrence index."""
from sites30 import *
from ast import literal_eval


def certify(d, targets):
    path = chain.ring(d, chain.HOME)
    occ = defaultdict(list)
    for i, (x, y, h) in enumerate(path):
        j = ix(x, y)
        occ[j].append(i)
        if j in targets:
            need(h == targets[j])

    def arrival(j, k):
        cycle, rem = divmod(k - 1, len(occ[j]))
        return cycle * len(path) + occ[j][rem]

    # The first read whose turn differs from the frozen one. Its pose still agrees.
    stop, where = min((arrival(j, price(d[j]) + 1), j) for j in occ)
    events = dict(period=len(path), stop=stop, where=point(where))
    for action in ["visit", "switch"]:
        hits = [(arrival(j, 1 if action == "visit" else price(d[j])), j)
                for j in targets if j in occ]
        if hits and min(hits)[0] <= stop:
            delta, j = min(hits)
            events[action] = (delta, j)

    # Check the exact departure of the first disagreement, including all revisits.
    board = bytearray(d)
    x, y, h = chain.HOME
    for i in range(stop + 1):
        need((x, y, h) == path[i % len(path)])
        j = ix(x, y)
        h = (h + (-1 if 1 <= board[j] <= 4 else 1)) % 4
        board[j] = (board[j] + 1) % 10
        x, y = x + (h == 1) - (h == 3), y + (h == 0) - (h == 2)
    need((x, y) != path[(stop + 1) % len(path)][:2])
    return events


def main():
    base = Path("work/preview") if "--live" in sys.argv else P
    rows = []
    stats = defaultdict(Counter)
    frames = {(*ident(r), r["stage"]): (r, d)
              for name in ("changed", "frozen") for r, d in frozen(base / (name + ".bin"))}
    for r in read(base / "site-cases.csv"):
        if r["cohort"] == "earlier" or r["reason"] != "open":
            continue
        m, d = frames[(*ident(r), r["stage"])]
        z = certify(d, {v[0]: v[1] for v in m["access"]["sites"]})
        row = {k: r[k] for k in ("cohort", "group", "trial", "strict", "stage", "clock")}
        row.update({k: z[k] for k in ("period", "stop", "where")})
        count = Counter(boards=1)
        for a in ("visit", "switch"):
            row[a + "_cell"] = row[a + "_offset"] = ""
            if a in z:
                delta, j = z[a]
                clock = int(r["clock"]) + delta
                if clock < int(r["through"]):
                    need(r[a + "_site"] == point(j) and clock == int(r[a + "_clock"]))
                    row[a + "_cell"] = point(j)
                    row[a + "_offset"] = delta
                    count[a] += 1
                    count[a + "_rescued"] += int(point(j) != r[a + "_guess"])
            if r[a + "_clock"] and int(r[a + "_clock"]) <= m["clock"] + z["stop"]:
                need(a in z)
        rows.append(row)
        for label in (["extra"] if r["group"] == "extra"
                      else ["all"] + (["primary"] if int(r["strict"]) else [])):
            stats[r["cohort"], label, r["stage"]].update(count)
    dump(base, "prefix", rows)
    dump(base, "prefix-summary", [
        dict(cohort=c, sample=g, stage=h, **{k: s[k] for k in (
            "boards", "visit", "visit_rescued", "switch", "switch_rescued")})
        for (c, g, h), s in sorted(stats.items())
    ])
    print(len(rows), "frozen home orbits and first differing positions checked")


if __name__ == "__main__":
    main()
