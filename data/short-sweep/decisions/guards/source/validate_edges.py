from fit import cases,get
from pathlib import Path
from csv import DictReader
from fractions import Fraction

assert __debug__
for w,h,L in cases:
    path=Path("output")
    E=get(path/'edges'/(w+'.csv'),h)
    new=get(path/'new'/(w+'.csv'),h)
    source={int(r['residue']):r for r in DictReader(open(path/'laws.csv')) if r['word']==w}
    q=len(source)
    assert len(new)==L+1 and E==new[:len(E)]
    area=E[400][2]
    failureY=failureA=None
    for x in range(400,L+1):
        record=source[x%q]
        y,t,s=new[x]
        if y+x!=int(record['level_plus_x']) and failureY is None:failureY=x
        if s!=area and failureA is None:failureA=x
        area+=int(record['slope'])*x+int(record['gain_minus_slope_x'])
    print(w,"frame",h,"period",q,"matched overlap",len(E)-1,"extra",len(new)-len(E),"last",new[L])
    print("first position mismatch",failureY,"first cumulative area mismatch",failureA)
    d={x:new[x+1][1]-new[x][1] for x in range(400,L)}
    ratios={x:Fraction(d[x],new[x+1][2]-new[x][2]) for x in d}
    print("moves per extra site",float(min(ratios.values())),float(max(ratios.values())))
    maxq=(L-500)//2
    widths=[p for p in range(1,maxq+1) if all(d[x]+d[x-2*p]==2*d[x-p] for x in range(L-100,L))]
    print("widths with no clock second-difference failures in final 100 tests through",maxq,widths)
    assert failureY is None and failureA is None
