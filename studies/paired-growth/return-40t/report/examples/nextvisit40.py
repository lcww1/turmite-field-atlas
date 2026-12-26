"""Check the trip delivering each recorded visit and the preceding trip.
The first-visit claim additionally needs the outer logs. Distinct starts
are indexed by the first growth trip and the original four-cycle."""
from return40 import *
from collections import Counter
def local(g):
    z=g[index(H)]
    side=1 if z>=5 else -1 if 1<=z<=3 else 0
    return bool(side and g[index((side,0))]==(0 if side==1 else 4)
                and right(g[index((side*2,0))])==(side<0))
def check():
    p=Path(__file__)
    fields={t:d for t,_,d in iter_unpack('<QQ20064s',decompress(p.with_suffix('.gz').read_bytes()))}
    with p.with_suffix('.csv').open()as f:rows=list(csv.DictReader(f))
    unique={}
    for row in rows:
        if not row['hit']:continue
        r={k:int(v)if v else -1 for k,v in row.items()}
        x,y=r['x'],r['y'];upper=x,y,r['h'];lower=x,-1-y,r['lower']
        prev=r['previous'];home=r['trip']
        g=bytearray(fields[prev])
        old=trip(g,upper)
        arr=trip(g,write=True)
        need(len(arr)==r['length']==home-prev and upper not in arr and H not in old)
        need(g==fields[home])
        frozen=trip(g);after=trip(g,write=True)
        need(frozen==after and len(after)==r['linked'])
        need(home+after.index(upper)==r['hit']==r['third']+r['delay'])
        need(int(lower in after)==r['partner'])
        if r['partner']:need(home+after.index(lower)==r['partner_read'])
        key=r['first'],r['square']
        res=(home,home-r['third'],len(arr),len(after),int(len(arr)==4 and local(fields[prev])),len(old),len(set(old)&set(after)))
        if key in unique:need(unique[key][0]==home)
        else:unique[key]=res
    print(len(rows),'pairs,',sum(bool(r['hit'])for r in rows),'visits,',sum(r['partner']=='1' for r in rows),'paired')
    print('distinct starts reaching a visit',len(unique))
    print('previous trip lengths',dict(Counter(r[2] for r in unique.values())))
    print('local four-step exchanges',sum(r[4]for r in unique.values()))
    print('elapsed home clocks from third change trip',sorted(r[1]for r in unique.values()))
    return unique
if __name__=='__main__':check()
