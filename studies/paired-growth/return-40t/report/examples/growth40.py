"""Replay the recorded 4 to 8 to 20 to 32 changes from home snapshots.
Verifies the two frozen circuits and the physical trip at each change.
The outer ledger survey separately checks the intervening visits.
"""
from return40 import need,trip,index,right,H,Path,iter_unpack,decompress,csv,sys
from collections import Counter
def audit(d,p,q,n,m):
    old=trip(d,p);low=trip(d,q)
    need(len(old)==len(low)==n and not set(old)&set(low))
    f=bytearray(d);path=trip(f,write=True)
    need(not any(v[:2] in (p[:2],q[:2]) for v in path))
    new=trip(f,p);down=trip(f,q)
    need(len(new)==len(down)==m and not set(new)&set(down))
    need(H not in set(new)|set(old)|set(low)|set(down))
    touched={z[:2] for z in path}
    changed={v for v in touched if right(d[index(v)])!=right(f[index(v)])}
    keep=len(set(old)&set(new))
    need(keep==len(set(low)&set(down)))
    return len(path),keep,len(changed&{z[:2]for z in old})
def measure():
    p=Path(__file__)
    fields={t:d for t,_,d in iter_unpack('<QQ20064s',decompress(p.with_suffix('.gz').read_bytes()))}
    rows=[]
    with p.with_suffix('.csv').open()as f:
        for r in csv.DictReader(f):
            x,y,h,b=(int(r[v])for v in ('x','y','h','lower'))
            for step,n,m in zip(('first','second','third'),(4,8,20),(8,20,32)):
                u=int(r[step]);length,keep,k=audit(fields[u],(x,y,h),(x,-1-y,b),n,m)
                rows.append(dict(**r,start=n,end=m,home=u,trip_length=length,retained=keep,turn_changes=k))
    need(len(fields)==len({r['home'] for r in rows}))
    print(len(rows)//3,'paired headings,',len({(r['first'],r['square'])for r in rows}),'distinct starts,',len(fields),'trips')
    for n in (4,8,20):
        print('from',n,'(retained poses, switched sites) per heading',dict(Counter(
            (r['retained'],r['turn_changes'])for r in rows if r['start']==n)))
    return rows
if __name__=='__main__':
    data=measure()
    if '--csv' in sys.argv:
        with open(sys.argv[sys.argv.index('--csv')+1],'w',newline='')as f:
            out=csv.DictWriter(f,data[0].keys(),lineterminator='\n');out.writeheader();out.writerows(data)
