"""Recompute copy-only tests and first physical visit, switch and gate counts."""
from observe import board, records, read, need, P, R
from conditional import test
from ast import literal_eval

walk=[r for r in records("report/raw/walk") if r["kind"] in ("I","C")]
need(len(walk)==101)
fields=read(P/"conditional.csv")
need(len(fields)==len(walk))
for r,u in zip(walk,fields):
    d=board(r)
    predictions,events=test(d)
    need(int(u["clock"])==r["t"] and all(v==int(u[k])==1 for k,v in predictions.items()))
    need(d[-55,75]%10==1 and int(u["writes_since_33T"])==0)
    if r==walk[0]:
        first=d
        before={(e["x"],e["y"]) for e in events}
    need(all(d.get(p,0)==first.get(p,0) for p in before))
gate={(int(r["x"]),int(r["y"])):int(r["h"]) for r in read("report/input/gates.csv")}
hits=[r for r in read("report/raw/walk.focus") if r["tag"]=="gate" and r["departure"]=="1"]
need(len(gate)==352 and len(hits)==sum(d[p]-first[p] for p in gate))
for r in hits:
    h=gate[int(r["x"]),int(r["y"])]
    need(int(r["gate_h"])==h and R[int(r["read"])]==r["turn"])
    need(int(r["exit"])==int(h==int(r["h"]) and r["turn"]=="L"))
ref=read("report/reference/registered34.csv")
for family in ("junction","next-ports"):
    ports={literal_eval(r["pose"])[:2]:r for r in ref if r["family"]==family}
    tr=[r for r in read("report/raw/walk.links") if (int(r["x"]),int(r["y"])) in ports]
    if family=="junction":
        need(len(tr)==sum(d[p]-first[p] for p in ports))
        counts={}
        for j,row in enumerate(tr):
            x,y,h,v=(int(row[u])for u in ("x","y","h","read"))
            a=ports[x,y]
            need((x,y,h)==literal_eval(a["pose"]))
            count=counts[x,y]=counts.get((x,y),0)+1
            need(v==(int(a["digit"])+count-1)%10)
            if j==0:need(a["first_visit"]=="1")
            if v in (0,4):
                need(a["first_switch"]=="1" and count==int(a["cost"]))
                break
        continue
    # The physical guard log records both halves. The forecast set is the
    # upper half, sufficient for first switches by the home reflection.
    tr=[r for r in read("report/raw/walk.links") if int(r["kind"]) & 262144]
    switch=next((i for i,r in enumerate(tr) if r["read"] in ("0","4")),len(tr))
    events=read(P/"first-visits.csv")
    need(len(events)==min(len(tr),switch+1))
    for i,(q,r) in enumerate(zip(tr,events)):
        p=tuple(int(q[k]) for k in ("x","y","h"))
        need(literal_eval(r["pose"])==p)
        need(q["t"]==r["clock"] and q["read"]==r["read"] and q["home"]==r["home"])
        if p[1]<0:
            need(0<i<switch)
            continue
        port=ports[p[:2]]
        need(literal_eval(port["pose"])==p)
        if i==0:need(port["first_visit"]=="1")
        if i==switch:need(port["first_switch"]=="1")
print("Checked all copied approaches, gate departures and original first-event comparisons.")

