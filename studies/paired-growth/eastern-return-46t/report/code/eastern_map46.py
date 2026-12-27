"""Regenerate the portable, self-contained 23-trip diagram from the small witness."""
import json,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'examples'))
from eastern46 import *

def line(path):
    # Every turn is a rounded lattice corner, joining the correct half-edges.
    a=[(20*(x+5),20*(13-y))for x,y,h in path]
    assert all(20<=x<=1100 and 20<=y<=520 for x,y in a)
    assert all(abs(x-u)+abs(y-v)==20 for (x,y),(u,v) in zip(a,a[1:]+a[:1]))
    def mid(p,q):return '%d %d'%((p[0]+q[0])//2,(p[1]+q[1])//2)
    return 'M'+mid(a[-1],a[0])+''.join('Q%d %d '%p+mid(p,q) for p,q in zip(a,a[1:]+a[:1]))+'Z'
def data():
    cases=list(iter_unpack('<QQ20064s',decompress(Path('report/examples/eastern46.gz').read_bytes())))
    rows,marks=run(cases)
    original=set(ring(cases[0][2],Z))
    out=[]
    for i,(u,k,d)in enumerate(cases):
        row,marks,f,after,steps=trace(u,k,d,original)
        assert row==rows[i]
        path=[p for p,c in steps]
        assert path==ring(d)
        text=[]
        for t,what,x,y,h,c in marks:
            text.append(f"{t:,}   {what}   ({x}, {y}, {'NESW'[h]})   read {c}")
        gap=None if i>=20 else next(t for t,w,*_ in trace(*cases[i+1],original)[1] if w=='join')-row['end']
        out.append(dict(row,starting=line(ring(d,Z)),closing=line(after),walk=line(path),marks=text,gap=gap))
    return out
def main():
    template=(Path(__file__).parent/'eastern-map.html.in').read_text()
    html=template.replace('@@DATA@@',json.dumps(data(),separators=(',',':')))
    page=Path('report/eastern.html')
    if '--write'in sys.argv:page.write_text(html)
    assert page.read_text()==html
    print('Eastern map reproduced from 23 home boards.')
if __name__=='__main__':main()
