"""Verify the infinite continuation and distinct visited counts including the head."""
from pathlib import Path
from collections import Counter,defaultdict
import csv,sys,json,hashlib,zlib,math
W='LRRLRLLR'
P=1580
T=3623952824064
D=(8,-8)
X=(0,1,0,-1);Y=(1,0,-1,0)
def save(path,rows):
    with path.open('w',newline='')as f:
        w=csv.DictWriter(f,fieldnames=rows[0].keys(),lineterminator='\n');w.writeheader();w.writerows(rows)
def move(x,y,h,c):
    g=(h+(1 if W[c%8]=='R'else -1))%4
    return x+X[g],y+Y[g],g
def read_corner(base):
    info=json.loads((base/'detection.json').read_text())
    assert info['clock']==T and info['bounds']==[-14334,19728,-31748,14069]
    assert info['head']==[19720,-31748,2] and info['departed']==623826624
    a,b,c,d=info['corner']
    assert [a,b,c,d]==[18140,19728,-31748,-30168]
    raw=zlib.decompress((base/'corner.zlib').read_bytes())
    assert len(raw)==(b-a+1)*(d-c+1)
    assert hashlib.sha256(raw).hexdigest()==info['corner_sha256']=='e597147492ec65829acbccd312480777ae10e6fac236a006c7efcbf195a23d7b'
    def code(x,y):
        if x>b or y<c:return 0
        assert x>=a and y<=d
        return raw[(y-c)*(b-a+1)+x-a]
    return info,code
def coordinates(x,y):
    q,r=divmod(x,8)
    return (x+y,r),q
def analyse(base,dest):
    info,code=read_corner(base)
    x,y,h=initial=tuple(info['head'])
    assert code(x,y)==0
    m=Counter();visits=[];by=defaultdict(list)
    for j in range(P):
        b=code(x,y)
        read=(b+m[x,y])%8
        px,py,g=move(x,y,h,read)
        visits.append(dict(phase=j,clock=T+j,x=x,y=y,incoming=h,read=read,turn=W[read],outgoing=g,write=(read+1)%8))
        tag,q=coordinates(x,y);by[tag].append((j,q))
        m[x,y]+=1
        x,y,h=px,py,g
    assert (x,y,h)==(initial[0]+8,initial[1]-8,initial[2])
    # Direct comparison of every future ray, including holes between sites.
    a=min(x for x,y in m);b=max(19728,max(x for x,y in m))
    c=min(-31748,min(y for x,y in m));d=max(y for x,y in m)
    witness={}
    for x,y in m:
        while x<=b and y>=c:
            before=code(x,y)%8
            after=(code(x+8,y-8)+m[x+8,y-8])%8
            assert before==after
            witness[x,y]=dict(x=x,y=y,before=before,next_initial=code(x+8,y-8)%8,next_visits=m[x+8,y-8],next_after=after)
            x+=8;y-=8
    # On a given class modulo full drift, the infinite fresh history is
    # ordered by j-qP and every generating read must equal its rank modulo 8.
    for events in by.values():
        for i,(j,q)in enumerate(sorted(events,key=lambda z:z[0]-P*z[1])):
            assert visits[j]['read']==i%8
    heads=[r['outgoing']for r in visits]
    least=[]
    for lag in range(1,P):
        if P%lag:continue
        at=next(i for i in range(P)if heads[i]!=heads[(i+lag)%P])
        least.append(dict(lag=lag,phase=at,other=(at+lag)%P,heading=heads[at],other_heading=heads[(at+lag)%P]))
    assert len(least)>0
    save(dest/'detected-cycle.csv',visits)
    save(dest/'forward-rays.csv',[witness[p]for p in sorted(witness)])
    save(dest/'least-period.csv',least)
    print('Period',P,'drift',D,'winding',sum(1 if r['turn']=='R'else -1 for r in visits)//4)
    print('Occupied',len(m),'classes',len(by),'peak',max(map(len,by.values())),'checked ray points',len(witness),'cycle bounds',a,b,c,d)
    # Exact union by integer intervals per class with inclusive right end.
    compact=[]
    for target in (T,4000000000000,8000000000000):
        dt=target-T
        copies,phase=divmod(dt,P)
        xp=visits[phase]['x']+8*copies
        yp=visits[phase]['y']-8*copies
        future=old=0;detail=[]
        left,right,low,high=info['bounds']
        for (height,r),events in sorted(by.items()):
            intervals=[]
            for j,q in events:
                if dt>=j:intervals.append((q,q+(dt-j)//P))
            merged=[]
            for a0,b0 in sorted(intervals):
                if not merged or a0>merged[-1][1]+1:merged.append([a0,b0])
                else:merged[-1][1]=max(b0,merged[-1][1])
            for u,v in merged:
                xx=8*u+r;xx1=8*v+r
                left=min(left,xx);right=max(right,xx1)
                low=min(low,height-xx1);high=max(high,height-xx)
                nold=0
                for q in range(u,v+1):
                    x=8*q+r;y=height-x
                    if x>19728 or y< -31748:break
                    nold+=code(x,y)>0
                old+=nold;future+=v-u+1
                detail.append(dict(height=height,residue=r,first_q=u,last_q=v,old=nold,count=v-u+1))
        area=info['departed']+future-old
        compact.append(dict(clock=target,complete_periods=copies,phase=phase,x=xp,y=yp,heading=visits[phase]['incoming'],read=visits[phase]['read'],
                            west=left,east=right,south=low,north=high,width=right-left+1,height=high-low+1,
                            prior_departure_sites=info['departed'],future_positions=future,prior_overlap=old,distinct_with_head=area))
        if dt==0:assert area==623826625
        else:
            assert len(detail)==len(by)
            save(dest/('area-'+str(target//10**12)+'T.csv'),detail)
        print(compact[-1])
    save(dest/'area.csv',compact)
if __name__=='__main__':
    assert __debug__
    analyse(*map(Path,sys.argv[1:]))
