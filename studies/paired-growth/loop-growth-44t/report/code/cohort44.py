"""Rebuild the cohort from recorded displacements and compare all changes of membership.
--collect extracts only the selected starting fields from local independent capture.
Default uses the saved fields, the raw outer ledger and rank list.
"""
from pathlib import Path
import csv,sys,time,struct,gzip,json,hashlib
from itertools import groupby
from collections import Counter
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'examples'))
from span44 import *
P=Path('report')
Q={'probe':(46,6,2),'entry':(45,4,1),'gate':(46,5,1),'east':(48,7,1),'north':(-6,46,0)}
A=43*10**12
B=44*10**12
gap=10**10
STORE=P/'witness/boards44.gz'
out=P/'data'
def seed():
    return bytearray(n%10 for n,_ in iter_unpack('<QQ',(P/'input/forty-three-trillion.bin').read_bytes()))
def sha(d):return hashlib.sha256(d).hexdigest()
def freeze(d):
    active=set();mask=set()
    for name,q in Q.items():
        R=ring(d,q)
        if H in R:active.add(name)
        else:
            check(all(outer(p)for p in R),name,'inner')
            mask.update(p[:2]for p in R)
    return mask,active
def target(rows,mask,active):
    return bool(active) or any(c in (0,4) and (eligible((x,y,h)) or (x,y) in mask)
        for t,x,y,h,c in rows)
def collect():
    # Recover home board by undoing the lead up to the first outer departure.
    prev=None
    mask,active=freeze(seed())
    w=Path('work/span');w.mkdir(exist_ok=True)
    for j in range(1,101):
        cap=A+j*gap
        r=Path('work/capture',str(cap));f=Path('work/ordinal',str(cap))
        while not (r/'check').is_file() or not (f/'check').is_file():
            if Path('work/flags/side-153').exists():raise RuntimeError('natural landing')
            time.sleep(4)
        with (r/'frames.bin').open('rb')as buf,(r/'frames.csv').open()as inp,(f/'events').open()as e:
            frames={int(a[1]):list(map(int,a))for a in csv.reader(inp)}
            by={k:[a[:5] for a in g]for k,g in groupby((tuple(map(int,a))for a in csv.reader(e)),lambda a:a[6])}
            # A boundary may cut a trip. Use the first block's snapshot and
            # test the whole physical trip, not just the fragment of its ledger.
            data=bytearray()
            for u,z in frames.items():
                if u==prev:continue
                check(prev is None or prev<u)
                prev=u
                if not target(by[u],mask,active) and cap-u>=40128:continue
                t,home,k,x,y,h,off=z
                buf.seek(off);d=bytearray(buf.read(20064))
                check(len(d)==20064 and 0<=t-u<40128)
                for _ in range(t-u):
                    x-=D[h][0];y-=D[h][1]
                    m=idx((x,y,h));d[m]=c=(d[m]-1)%10
                    h=(h+(1 if 1<=c<=4 else -1))%4
                check((x,y,h)==H)
                b=d.copy();path=[];p=H;rows=[]
                while True:
                    if outer(p):rows.append((u+len(path),*p,b[idx(p)]))
                    path.append(p);p=step(b,p,True)
                    if p==H:break
                    check(len(path)<40128)
                check(by[u]==[a for a in rows if a[0]<cap])
                if not target(rows,mask,active):continue
                check(freeze(d)==(mask,active) and u+len(path)<=B)
                data+=struct.pack('<QQ20064s',u,k+1,d)
                mask,active=freeze(b)
            (w/str(cap)).write_bytes(data)
            print(j,len(by),len(data)//20080,sorted(active),flush=True)
    with STORE.open('wb')as f,gzip.GzipFile(filename='',fileobj=f,mode='wb',mtime=0,compresslevel=4)as g:
        for j in range(1,101):g.write((w/str(A+j*gap)).read_bytes())
def parse(f):
    with f.open()as inp:return list(csv.DictReader(inp))
def save(name,keys,rows):
    q=out/(name+'44.csv')
    if '--write' in sys.argv:
        with q.open('w',newline='')as f:
            w=csv.DictWriter(f,keys,lineterminator='\n');w.writeheader();w.writerows(rows)
    check(parse(q)==[{k:str(v)for k,v in r.items()}for r in rows],name)
def ledger(p):
    with p.open()as f:
        next(f)
        for u,g in groupby((tuple(map(int,r))for r in csv.reader(f)),lambda r:r[6]):
            yield u,[r[:5]for r in g]
def true_events(d,u,k,current):
    # No graph compression. Enumerate frozen home orbits on the writing replay.
    b=bytearray(d);p=H;events=[];rows=[];t=u
    while True:
        c=b[idx(p)]
        if outer(p):rows.append((t,*p,c))
        for n,q in Q.items():
            if p==q:events.append([n,t,'read',list(p),c])
        ant=step(b,p,True)
        if c in (0,4):
            orbit=set(ring(b))
            nxt={n for n,q in Q.items() if q in orbit}
            for n in nxt^current:events.append([n,t,'join'if n in nxt else 'cut',list(p),c])
            current=nxt
        p=ant;t+=1
        if p==H:break
        check(t-u<40128)
    call=dict(type='event',home=u,end=t,trip=k,events=sorted(events,key=lambda e:(e[1],e[0])),
              at_close=[int(n in current)for n in Q],before=sha(d),after=sha(b))
    return rows,call,b

def examine():
    ranks={int(r['home']):int(r['rank'])for r in parse(out/'outer-ranks.csv')}
    raw=dict(ledger(P/'raw/walk.outer'))
    check(list(raw)==list(ranks))
    seen=set();mask,active=freeze(seed());next_u=None
    cases=iter(iter_unpack('<QQ20064s',decompress(STORE.read_bytes())))
    events=[];jobs=[];n=0;total=0;boards={};nt=0;checked=set()
    for u,rows in raw.items():
        total+=len(rows)
        if active:check(next_u==u)
        if not target(rows,mask,active):continue
        t,k,d=next(cases);check(t==u and k==ranks[t] and freeze(d)==(mask,active))
        n+=1
        actual,record,b=true_events(d,u,k,active)
        next_u=record['end'];check(actual==rows and next_u<=B)
        if record['events']:events.append(record)
        mask,active=freeze(b)
        sw,opened,L,f,C=replay(u,d)
        check(b==f and u+len(L)==next_u)
        count=sum(eligible(p)for i,p,c,v in sw)
        nt+=count
        if opened:
            boards[u]=d
            check(next_u+len(C)<=B)
            # Independent ledger confirmation for every next-trip outer read.
            bb=b.copy();expected=[]
            for i,p in enumerate(C):
                if outer(p):expected.append((next_u+i,*p,bb[idx(p)]))
                step(bb,p,True)
            check(expected==raw.get(next_u,[]),next_u)
            for row in opened:jobs.append(row)
            checked.add(next_u)
    check(next(cases,None)is None)
    check(nt==sum(eligible((x,y,h))and c in (0,4)for g in raw.values()for t,x,y,h,c in g))
    comp=dict(trips=len(raw),reads=total,selected=n,changes=nt,splices=len(jobs),
        following=len(checked),other=nt-len(jobs),event_trips=len(events))
    print(comp)
    save('scope',list(comp),[comp])
    save('span',list(jobs[0]),jobs)
    stat=Counter('all' if r['size']==r['unbroken']else 'none' if not r['unbroken'] else 'part' for r in jobs)
    print(stat,{key:sum(r[key]for r in jobs)for key in ('size','unbroken','at_home','back','outer','outer_close','outer_back')})
    names=['home','end','trip','name','clock','kind','pose','read','linked_at_close']
    results=[dict(zip(names,[ev['home'],ev['end'],ev['trip'],*x,ev['at_close'][list(Q).index(x[0])]]))
             for ev in events for x in ev['events']]
    save('passage',names,results)
    return events,jobs,boards
if __name__=='__main__':
    if '--collect'in sys.argv:collect()
    else:examine()
