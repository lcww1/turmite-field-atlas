"""Pre-outcome rules. A port maps a row-major site to (heading, digit, cost)."""
from plan30 import cost, need, ix
from order30 import order
from collections import Counter


def chains(ports):
    incoming, outgoing = {}, {}
    for i, (h, v, n) in ports.items():
        need(n == cost[v])
        b = (h + (-1 if 1 <= v <= 4 else 1)) % 4
        x = i % 132 - 55 + (b == 1) - (b == 3)
        y = i // 132 - 76 + (b == 0) - (b == 2)
        if not (-55 <= x <= 76 and -76 <= y <= 75):
            continue
        j = ix(x, y)
        if j in ports and ports[j][0] == b and (x, y) != (0, 0):
            need(j not in incoming)
            outgoing[i] = j
            incoming[j] = i
    paths, left = [], set(ports)
    earlier, full = [], []
    for i in sorted(left - incoming.keys()):
        path = []
        low = 100
        while True:
            left.remove(i)
            path.append(i)
            if ports[i][2] < low:
                low = ports[i][2]
                earlier.append(i)
            if i not in outgoing:
                break
            i = outgoing[i]
        full.append(min(path, key=lambda k: ports[k][2]))
        paths.append(path)
    # Closed components with no entry from home.
    cycles = []
    while left:
        i = min(left)
        path = []
        while i in left:
            path.append(i)
            left.remove(i)
            i = outgoing[i]
        need(i == path[0])
        cycles.append(path)
    return dict(paths=paths, cycles=cycles, prior=earlier, winners=full)


def predictions(plan, d):
    ports = {j:(h,v,n) for j,h,side,v,n,t,g in plan["sites"]}
    result = chains(ports)
    result.update(order(plan,d))
    roots = {p[0] for p in result["paths"]}
    eligible = set(result["winners"])
    prior = set(result["prior"])
    result["visit31"] = [i for i in result["order_visit"] if i in roots]
    result["switch31"] = [i for i in plan["switch"] if i in eligible]
    result["prior31"] = [i for i in plan["switch"] if i in prior]
    result["route31"] = [i for i in plan["route_switch"] if i in eligible]
    # Score survival at all possible sites; no later information is needed.
    result["hold31"] = [j for j,h,s,v,n,t,g in plan["sites"] if g == 0]
    return result
