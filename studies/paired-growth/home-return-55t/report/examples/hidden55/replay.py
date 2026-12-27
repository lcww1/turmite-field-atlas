"""60 complete natural trips, including the delivery, with no skipped steps."""
from pathlib import Path
import csv,gzip,json,hashlib
base=Path(__file__).resolve().parent
H=(0,0,0);Z=(46,6,2);start=51492385307684
def need(test):
    if not test:raise ValueError('hidden trip mismatch')
def index(p):
    x,y,h=p
    need(-55<=x<=76 and -76<=y<=75)
    return (y+76)*132+x+55
def move(d,p,write=False):
    x,y,h=p;i=index(p);c=d[i]
    h=(h+(-1 if 1<=c<=4 else 1))%4
    if write:d[i]=(c+1)%10
    return x+(h==1)-(h==3),y+(h==0)-(h==2),h
def route(d,p):
    q=p;out=[]
    while True:
        out.append(q);q=move(d,q)
        if q==p:return out
        need(len(out)<40128)
def radius(p):return max(abs(p[0]),p[1],-1-p[1])
def run():
    d=bytearray(gzip.decompress((base/'home.gz').read_bytes()))
    raw=(base/'block150.json').read_bytes()
    a,b,h,stamp=(base/'receipt.txt').read_text().strip().split(',',3)
    need(int(a)<start<int(b)and hashlib.sha256(raw).hexdigest()==h)
    pred={x[1]:x for u,v,f,m in json.loads(raw)['events']if u>=start for x in f if x[0]=='probe'}
    hits=[];entries=[];samples=[];outer=[];p=H;t=start;delays=[];previous=None
    for i in range(1,61):
        u=t;road=route(d,H);old=route(d,Z);near=min(map(radius,old))
        far=max(map(radius,road));linked=Z in road
        need(linked==(i==60))
        if i<60:need(far<=18)
        for q in road:
            need(p==q)
            c=d[index(q)]
            if p==Z:hits.append((t,t-u,c))
            if radius(p)>=27:outer.append([t,*p,c])
            p=move(d,q,True)
            if c in (0,4):
                r=route(d,H);now=Z in r
                if now and not linked:
                    x=pred[t];entries.append(t);previous=t
                    need(x[2]==list(q)and x[3]==list(Z)and x[5]==r.index(Z))
                    prefix={index(w)for w in r[:r.index(Z)]}
                    suffix=r[r.index(p):] if p!=H else []
                    danger=[(k,w)for k,w in enumerate(suffix,1)if index(w)in prefix and d[index(w)]in(0,4)]
                    need(x[8]==(danger[0][0]if danger else 0))
                if linked and not now and i<60:
                    need(t-previous==pred[previous][8]and list(q)==pred[previous][9])
                    delays.append(t-previous)
                linked=now
            t+=1
        need(p==H)
        new=route(d,Z)
        if old!=new:
            samples.append(dict(trip=i,home=u,n=len(road),far=far,old=len(old),near=near,new=len(new),
                after=min(map(radius,new)),linked=int(linked),target=old,ant=road))
    need(len(entries)==7 and set(entries)==set(pred))
    need(delays==[63,11,9,1,7,29]and entries[-1]==51492385308677 and pred[entries[-1]][8:]==[0,[],280,636])
    need([s['trip']for s in samples]==[1,7,55,59,60])
    need([s['after']for s in samples]==[6,3,1,0,45])
    need(hits==[(51492385308960,280,5)]and t==51492385309316)
    with (base/'outer.csv').open()as f:
        it=csv.reader(f);next(it);need(outer==[list(map(int,line))for line in it])
    print('Switches by trip, initial and final radius and link at close')
    for s in samples:print(s['trip'],s['near'],s['after'],s['linked'])
    print('First losses',delays,'then delivery',hits,'outer departures',len(outer))
    return samples
if __name__=='__main__':run()
