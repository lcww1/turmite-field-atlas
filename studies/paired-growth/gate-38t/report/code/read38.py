"""Independent site forecast from the 37 trillion field."""
from advance38 import *
from itertools import product
from pathlib import Path
SITES=((43,1),(43,-2),(45,1),(45,-2))
SEEDS=((47,10,3),(47,9,0),(47,10,1),(47,11,2))
def groups(d):return [cycle(d,z)for z in SEEDS]
def targets(d):
    import csv
    reg=set(p[:2]for s in groups(d)for p in s)
    check(list(map(len,groups(d)))==[4,16,16,20])
    ring=cycle(d,(45,1,0))
    check(len(ring)==44 and H not in ring and all(s in {p[:2] for p in ring}for s in SITES[2:]))
    cell={(int(r['x']),int(r['y']))for r in csv.DictReader(open('report/reference/balanced37.csv'))}
    return reg|set(SITES)|cell|{p[:2] for p in ring}
def step(z,c):
    x,y,h=z;h=(h+(-1 if 1<=c<=4 else 1))%4
    return x+(h==1)-(h==3),y+(h==0)-(h==2),h
def project(active):
    # Brute force on all sixteen colour classes. Unread bits are arbitrary.
    out=set()
    for a,b,x,y in product((0,1),repeat=4):
        if not all(z not in active or f for z,f in zip(SITES,(a,b,x,y))):continue
        tag=(not (x and y),bool(x or y))
        out.add((tag if a else (),tag if b else ()))
    return len(out)
def calls():
    d=seed();sites=targets(d);watch=bytearray(A)
    for x,y in sites:watch[max(y,-1-y)*132+55+x]=1
    active=set(SITES[:2]);u=BEGIN;rank=0;cap=BEGIN+BLOCK
    while u<END:
        out=subprocess.check_output(['work/extra38',str(cap-u)],input=d[A:]+watch)
        line,buf=out.split(b'\n',1)
        hit,moves,n,_,span=map(int,line.split())
        e=whole(buf);v=u+moves;rank+=n
        if hit:
            start,z=undo(e)
            check(z==span)
            f=start.copy();p=H;events=[];before=[len(a)for a in groups(f)]
            for t in range(v-span,v):
                x,y,h=p;c=initial(f,p);k=132*(y+76)+x+55
                if (x,y) in sites and t<END:
                    a=project(active)
                    if (x,y)in SITES:active.add((x,y))
                    events.append([t,x,y,h,c,a,project(active)])
                f[k]=(c+1)%10;p=step(p,c)
            check(p==H and f==e)
            if events:yield dict(type='event',home=v-span,end=v,rank=rank,events=events,before=before,after=[len(a)for a in groups(e)])
        if v>=cap:
            w=v;f=e;idx=rank
            while w>cap:
                f,z=undo(f);w-=z;idx-=1
            yield dict(type='block',checkpoint=cap,home=w,rank=idx,board=digest(f))
            cap+=BLOCK
        u=v;d=e
def main():
    dest=P/'forecasts/reads38.jsonl'
    if '--replay'in sys.argv:
        with dest.open()as f:
            for v,line in zip(calls(),f,strict=True):check(v==json.loads(line)['call'])
        print('Reproduced read calls.')
    else:
        with dest.open('x')as f:
            for v in calls():
                t=now()
                print(json.dumps(dict(at=t,call=v),separators=(',',':')),file=f,flush=True)
                os.fsync(f.fileno())
                print(t,v.get('checkpoint',v['home']),v.get('events',[])[:3],flush=True)
if __name__=='__main__':main()
