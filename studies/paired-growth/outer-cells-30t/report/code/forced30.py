"""Post-run pruning by forced immediate predecessors, with the original calls unchanged."""
from sites30 import *
from ast import literal_eval


def predecessors(ports):
    # keys are board indices. A port has (heading, digit, visits required).
    incoming = {}
    for i, (h, digit, cost) in ports.items():
        need(price(digit) == cost)
        b = (h + (-1 if 1 <= digit <= 4 else 1)) % 4
        x, y = i % 132 - 55, i // 132 - 76
        dx, dy = D[b]
        x += dx
        y += dy
        if not (-55 <= x <= 76 and -76 <= y <= 75):
            continue
        j = ix(x, y)
        if j in ports and ports[j][0] == b and (x, y) != (0, 0):
            need(j not in incoming)
            incoming[j] = i
    return incoming


def analyse(ports):
    before = predecessors(ports)
    ruled = {}
    for j, i in before.items():
        r = i
        depth = 1
        while True:
            if ports[r][2] <= ports[j][2]:
                ruled[j] = (r, depth)
                break
            if r not in before:
                break
            r = before[r]
            depth += 1
            need(depth <= len(ports))
    return before, ruled


def main():
    base = Path("work/preview") if "--live" in sys.argv else P
    frames = {(*ident(r),r["stage"]): r for name in ("changed", "frozen")
              for r,d in frozen(base / (name + ".bin"))}
    records = []
    stats = defaultdict(Counter)
    for row in read(base / "site-cases.csv"):
        if row["cohort"] == "earlier" or row["reason"] != "open":
            continue
        meta = frames[(*ident(row),row["stage"])]
        plan = meta["access"]
        ports = {i:(h,v,n) for i,h,s,v,n,t,g in plan["sites"]}
        before, ruled = analyse(ports)
        record = {k:row[k] for k in ("cohort","group","trial","stage","clock")}
        counts = Counter(boards=1, sites=len(ports), visit_out=len(before), switch_out=len(ruled))
        for action,excluded in (("visit",before),("switch",ruled)):
            if row[action+"_clock"]:
                target = ix(*literal_eval(row[action+"_site"]))
                need(target not in excluded, record, action, target)
                counts[action] += 1
                for name in (action, "route_"+action):
                    order = plan[name]
                    top = next(i for i in order if i not in excluded)
                    counts[name+"_removed"] += int(order[0] != top)
                    counts[name+"_fixed"] += int(order[0] != top and target == top)
                    record[name+"_after"] = point(top)
        records.append(record | counts)
        for label in (["extra"] if row["group"] == "extra"
                      else ["all"] + (["primary"] if int(row["strict"]) else [])):
            stats[row["cohort"], label, row["stage"]].update(counts)
    columns = sorted(set.union(*(set(r) for r in records)))
    dump(base, "filtered", [{k:r.get(k,"") for k in columns} for r in records])
    cols = sorted(set.union(*(set(s) for s in stats.values())))
    dump(base, "filtered-summary", [
        dict(cohort=c, sample=g, stage=h, **{k: s[k] for k in cols})
        for (c,g,h),s in sorted(stats.items())
    ])
    print(len(records), "eligible boards. All observed first visits and switches survived.")
    rows = []
    for name, folder in [("start",LOCK),("finish",P)]:
        if name == "finish" and "--live" in sys.argv:
            continue
        for kind in ("junction","next-ports"):
            ports = {}
            for r in read(folder / (kind+".csv")):
                if kind == "junction":
                    x,y,h = literal_eval(r["port"])
                    v = int(r["initial"])
                else:
                    x,y,h,v = (int(r[k]) for k in ("x","y","h","digit"))
                j = ix(x,y)
                need(j not in ports)
                ports[j] = (h,v,int(r["visits"]))
            before, ruled = analyse(ports)

            def show(i):
                return (i % 132 - 55,i // 132 - 76,ports[i][0])

            print(name,kind,len(ports),"arrows",len(before),"excluded",len(ruled))
            for j,(h,v,n) in ports.items():
                rows.append(dict(at=name, family=kind, pose=show(j), digit=v, cost=n,
                    preceding=show(before[j]) if j in before else "",
                    earlier_switch=show(ruled[j][0]) if j in ruled else "",
                    distance=ruled[j][1] if j in ruled else "",
                    possible=int(j not in ruled)))
    dump(base,"forced-approaches",rows)
    import chain
    board = bytearray(Path("report/witness/west30.bin").read_bytes())
    need(len(board) == 20064)
    route = chain.home(board)
    start = 29783697461628
    need(len(route) == 732)
    need(tuple(route[255][:4]) == (46,11,1,6) and tuple(route[256][:4]) == (46,10,2,6))
    for x, y in [(46,11),(46,10)]:
        need(board[ix(x,y)] == 7)
    logs = read("work/run/walk.links" if "--live" in sys.argv else "report/raw/walk.links")
    trace = []
    for e in logs:
        if int(e["home"]) == start:
            i = int(e["t"]) - start
            need(tuple(route[i][:4]) == tuple(int(e[z]) for z in ("x","y","h","read")))
            trace.append(i)
    need(255 in trace and 256 in trace)
    dump(base, "western-trip", [dict(clock=start+i,delta=i,x=v[0],y=v[1],h=v[2],
             digit=v[3],turn="L" if 1 <= v[3] <= 4 else "R", logged=int(i in trace))
             for i,v in enumerate(route)])


if __name__=="__main__":
    main()
