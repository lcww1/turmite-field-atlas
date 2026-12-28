"""Frozen-order forecast. No writes, later digits or physical ledger."""
from span44 import *
def square(d):
    road=ring(d)
    check(len(road)==4 and len(set(q[:2]for q in road))==4)
    digits=[d[idx(q)]for q in road]
    check(digits==digits[::-1])
    switches=[i for i,c in enumerate(digits)if c in (0,4)]
    ports=[opposite(road[i])for i in switches]
    pieces=[];permutation=[]
    for p in ports:
        v=step(d,p);seg=[]
        while v not in ports:
            seg.append(v);v=step(d,v)
            check(len(seg)<40128)
        pieces.append(seg+[v]);permutation.append(ports.index(v))
    check(sorted(permutation)==list(range(len(ports))))
    t=0;route=[];chosen=[]
    while True:
        check(road[t]not in route)
        route.append(road[t])
        if t in switches:
            i=switches.index(t);chosen.append(i)
            route.extend(pieces[i]);t=switches[permutation[i]]
        t=(t+1)%4
        if not t:break
    check(len(set(route))==len(route))
    return digits,switches,permutation,pieces,chosen,route
