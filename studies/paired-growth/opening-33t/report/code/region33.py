"""Refresh the necessary crossing bounds at each preceding home.
The starting 203 poses, once identified, are a fixed geometric test even
if the colour-dependent circuit later changes or splits.
"""
from barrier33 import *
from guards import cuts,R,digitfield,reverse_arc,sprout
from race29 import dump
from observe import records,read,board

def region():
    def row(v):
        if v==0:return -42,42
        if v==1:return -42,45
        if v<=6:return -43,48
        if v<=8:return -43,49
        if v<=46:return -44,49
        if v==47:return -41,49
        if v==48:return -32,49
        return -29,48
    cells=set()
    for y in range(-50,50):
        a,b=row(max(y,-1-y))
        cells.update((x,y) for x in range(a,b+1))
    gates=set()
    for y in range(-51,51):
        for x in range(-45,51):
            if (x,y) in cells:continue
            for h in range((x+y)%2,4,2):
                if (x-(0,1,0,-1)[h],y-(1,0,-1,0)[h]) in cells:gates.add((x,y,h))
    return cells,gates

def profile(src):
    base,arc=seeddata()
    start=set(cycle(base,C))
    box,exits=region()
    check((len(box),len(exits))==(9284,203) and exits<=start and C in exits and W in exits)
    check(exits==perimeter(base,arc)[3])
    check(not any(q[:2] in box for q in arc))
    check(set(cycle(digitfield(board(src[0])),C))==start)
    for r in src:
        t,f=cuts(R,r)
        d=digitfield(f)
        a=cycle(d,C)
        w=cycle(d,W)
        active=W in a
        target=reverse_arc(R,sprout(152),f)
        diff=set(a)^start
        meeting=len(set(p[:2] for p in a)&set(q[:2] for q in target))
        u=dict(checkpoint=r["t"],home=t,same=int(active),centre=len(a),western=len(w),
           changed=len(diff),exits=len(exits&set(a)),reverse_same=int(target==arc),
           common_cells=meeting,first="",after="",total="",out="",unavoidable="")
        if target and H not in w:
            g=Graph(d,target)
            weight=lambda v:1+cost(v)
            h,m=g.home,g.middle
            hs,_=g.solve(h,weight)
            ms,_=g.solve(m,weight)
            avoid,_=g.solve(h,weight,m)
            unavoidable=int(not (avoid.keys() & (g.goals|g.out)))
            u.update(first=hs[m],after=min(ms[v] for v in g.goals if v in ms),
                     total=min(hs[v] for v in g.goals if v in hs),out=min(hs[v] for v in g.out if v in hs),
                     unavoidable=unavoidable)
            if unavoidable:check(u["first"]+u["after"]==u["total"])
        yield u

def main():
    live="--live" in sys.argv
    a=list(records("work/run/walk" if live else "report/raw/walk"))
    a=[r for r in a if r["kind"] in ("I","C")]
    if not live:check(len(a)==101)
    z=list(profile(a))
    for k in ("same","changed","reverse_same","common_cells","unavoidable","first","after","total","out"):
        print(k,sorted(Counter(r[k] for r in z).items(),key=str)[:16])
    print(z[-1])
    dump(Path("work/preview" if live else "report/data"),"profile33",z)
if __name__=="__main__":main()
