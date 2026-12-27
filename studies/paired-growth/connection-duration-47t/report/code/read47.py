"""Independent site forecast from the 46 trillion cut."""
from advance47 import *
from itertools import product
from pathlib import Path
SITES=((43,1),(43,-2),(45,1),(45,-2))
SEEDS=((47,10,3),(47,9,0),(47,10,1),(47,11,2))
def groups(d):return [cycle(d,z)for z in SEEDS]
def targets(d):
    import csv
    reg=set(p[:2]for s in groups(d)for p in s)
    watched=set(SITES)|reg|{(40,1),(40,2),(44,3),(44,4),(44,-4),(44,-5),(-6,46),(-5,46),(-6,-47),(-5,-47),(44,1),(44,-2),(41,0),(41,-1),(37,1),(38,2),(35,2),(35,-3)}|{(x,y) for x in range(45,49) for y in range(-76,76)}
    for r in csv.DictReader(open('report/reference/inverse38.csv')):
        if r['test']!='open':continue
        for s in r['upper_changes'].split():
            x,y,_=map(int,s.split('/'));watched.update(((x,y),(x,-1-y)))
    for name in ['ring44','balanced37']:
        for r in csv.DictReader(open('report/reference/'+name+'.csv')):watched.add((int(r['x']),int(r['y'])))
    for pose in [(43,1,2),(43,-2,1),(45,1,2),(45,-2,3),(44,0,2),(48,10,0)]:
        watched.update(z[:2]for z in cycle(d,pose))
    check(all(max(abs(x),y,-1-y)>=27 for x,y in watched))
    return watched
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
    active=set(SITES);u=BEGIN-28;rank=0;cap=BEGIN+BLOCK
    while u<END:
        out=subprocess.check_output(['work/extra47',str(cap-u)],input=d[A:]+watch)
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
    dest=P/'forecasts/reads47.jsonl'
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
