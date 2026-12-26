"""Census of complete home trips with at least one physical outer-band departure.
The archived sample contains one starting digit board per eligible trip.
"""
from pathlib import Path
import csv,sys,time,struct,gzip
from collections import Counter
sys.path.insert(0,'report/examples')
from routes43 import H,Path,idx,trip,examine,need
START=42*10**12
END=43*10**12
GAP=10**10
STORE=Path('report/witness/routes43.bin.gz')
OUT=Path('report/data')
live='--live' in sys.argv
def load(p):
    with p.open()as f:return list(csv.DictReader(f))
def save(name,data):
    file=OUT/(name+'43.csv')
    if live:
        with file.open('w',newline='')as f:
            w=csv.DictWriter(f,list(data[0]),lineterminator='\n')
            w.writeheader();w.writerows(data)
    else:need(load(file)==[{k:str(v)for k,v in r.items()}for r in data])
def outer(p):
    return max(abs(p[0]),p[1],-p[1]-1)>=27
def snapshot(folder):
    with (folder/'frames.bin').open('rb')as f,(folder/'frames.csv').open()as data:
        for row in csv.reader(data):
            t,home,rank,x,y,h,offset=map(int,row)
            f.seek(offset);d=bytearray(f.read(20064))
            need(len(d)==20064 and 0<=t-home<40128)
            for _ in range(t-home):
                x-=(0,1,0,-1)[h];y-=(1,0,-1,0)[h]
                j=idx((x,y,h));d[j]=c=(d[j]-1)%10
                h=(h+(1 if 1<=c<=4 else -1))%4
            need((x,y,h)==H)
            yield t,home,rank,d
def measure():
    if live:
        Path('work/routes').mkdir(exist_ok=True)
    allrows=[];selection=[];last=None
    for j in range(100):
        t=START+(j+1)*GAP
        folder=Path('work/capture',str(t));q=Path('work/routes',str(t))
        if live:
            while not (folder/'check').exists():
                if Path('work/flags/side-153').exists():sys.exit('natural landing')
                time.sleep(5)
        trips=mid=multi=overlap=partial=0
        results=[];data=bytearray()
        for first,u,rank,d in snapshot(folder):
            if last==u:overlap+=1;continue
            need(last is None or u>last);last=u
            P,f,sw=trip(d);n=len(P);i=n//2-1
            need(outer(P[first-u])and not any(outer(p)for p in P[:first-u]))
            if u<START or u+n>END:partial+=1;continue
            trips+=1
            if i not in sw or i+1 not in sw:continue
            mid+=1
            r,v=examine(d,9,(P,f,sw))
            multi+=int(r['old']>=3)
            results.append(dict(block=j,clock=u,rank=rank,first_outer=first,**r))
            data+=struct.pack('<QQ20064s',u,rank,d)
        if live:q.write_bytes(data)
        allrows.extend(results)
        selection.append(dict(block=j,trips=trips,overlap=overlap,partial=partial,eligible=mid,multi=multi))
        print(j,trips,mid,multi,len(allrows),max((v['distance']for v in results),default=0),flush=True)
    if live:
        with STORE.open('wb')as f,gzip.GzipFile(filename='',fileobj=f,mode='wb',mtime=0,compresslevel=4)as g:
            for j in range(100):g.write(Path('work/routes',str(START+(j+1)*GAP)).read_bytes())
    save('routeBlocks',selection);save('routes',allrows)
    print('Total',len(allrows),sum(r['trips']for r in selection),sum(r['multi']for r in selection))
def replay():
    rows=load(OUT/'routes43.csv')
    with gzip.open(STORE,'rb')as f,Path('report/raw/walk.outer').open()as trace:
        next(trace);event=next(trace,None)
        for row in rows:
            u,rank,raw=struct.unpack('<QQ20064s',f.read(20080))
            need(u==int(row['clock'])and rank==int(row['rank']))
            d=bytearray(raw)
            parts=trip(d)
            z,_=examine(d,9,parts)
            need(all(row[k]==str(v)for k,v in z.items()))
            while event and int(event.split(',',1)[0])<u:event=next(trace,None)
            checks=0
            for i,p in enumerate(parts[0]):
                if outer(p):
                    t,x,y,h,c,_,home=map(int,event.split(','))
                    need((t,x,y,h,c,home)==(u+i,*p,d[idx(p)],u))
                    if checks==0:need(t==int(row['first_outer']))
                    event=next(trace,None);checks+=1
                d[idx(p)]=(d[idx(p)]+1)%10
            need(checks>0 and (not event or int(event.split(',',1)[0])>=u+z['n']))
        need(not f.read(1))
    print('Replayed',len(rows),'route cases and matched their physical outer reads.')
if __name__=='__main__':
    if live or '--capture'in sys.argv:measure()
    else:replay()
