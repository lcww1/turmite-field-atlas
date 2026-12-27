"""A four-move home trip can deliver a distant pose. All clocks precede departures."""
from pathlib import Path
import csv,gzip,struct
H=(0,0,0)
def need(b):
    if not b:raise ValueError('four-move comparison')
def index(p):
    x,y,h=p;need(-55<=x<=76 and -76<=y<=75)
    return (y+76)*132+x+55
def forward(b,p,write=False):
    x,y,h=p;i=index(p);c=b[i]
    h=(h+(-1 if 1<=c<=4 else 1))%4
    if write:b[i]=(c+1)%10
    return x+(h==1)-(h==3),y+(h==0)-(h==2),h
def cycle(d,p=H):
    s=p;path=[]
    while True:
        path.append(p);p=forward(d,p)
        if p==s:return path
        need(len(path)<40128)
def inspect(t,d):
    path=cycle(d)
    need(len(path)==4 and len({p[:2]for p in path})==4)
    digits=[d[index(p)]for p in path]
    need(digits==digits[::-1])
    ix=[i for i,c in enumerate(digits)if c in(0,4)]
    need(ix in ([0,3],[1,2],[0,1,2,3]))
    ports=[(x,y,h^2) for i in ix for x,y,h in [path[i]]]
    # Each old segment starts just after one opposite heading
    # and runs up to and including the next such heading.
    seg=[];to=[]
    for p in ports:
        q=forward(d,p);a=[]
        while q not in ports:
            a.append(q);q=forward(d,q);need(len(a)<=40128)
        seg.append(a+[q]);to.append(ports.index(q))
    need(sorted(to)==list(range(len(ix))))
    # Predict the entire next trip in order from the old segments.
    projected=[];i=0;kept=[]
    while True:
        need(i not in kept);projected.append(path[i]);kept.append(i)
        if i in ix:
            j=ix.index(i);projected.extend(seg[j]);i=ix[to[j]]
        i=(i+1)%4
        if i==0:break
    union=set().union(*seg)
    need(sum(map(len,seg))==len(union))
    if len(ix)==2:
        m,n=ix
        if to==[1,0]:expect=path[:m+1]+seg[0]+path[n+1:]
        else:expect=path[:m+1]+seg[0]+path[m+1:n+1]+seg[1]+path[n+1:]
        need(projected==expect)
    # Now replay writes and trace every individual connected pose set.
    b=bytearray(d);p=H;joined=set();lost=set();last=set()
    for q in path:
        need(q==p);p=forward(b,p,True);now=union.intersection(cycle(b))
        joined.update(now-last);lost.update(last-now);last=now
    need(p==H and cycle(b)==projected)
    if len(ix)==2:
        need(union==joined)
        need(lost==(set(seg[1]) if to==[1,0] else set()))
    rows=[]
    for j,q in enumerate(projected):
        need(q==p)
        if max(abs(p[0]),p[1],-1-p[1])>=27:rows.append((t+4+j,*p,b[index(p)]))
        p=forward(b,q,True)
    need(p==H)
    row=dict(home=t,digits=''.join(map(str,digits)),switches=' '.join(map(str,ix)),
      order=' '.join(map(str,to)),kind=('both pairs'if len(ix)==4 else 'one circuit'if to[0] else 'two circuits'),
      lengths=' '.join(str(len(a))for a in seg),joined=len(joined),ever_lost=len(lost),
      retained=len(last),trip=len(projected),outer=len(rows))
    return row,rows
def main():
    base=Path(__file__).resolve().parent
    z=(-18,37,3);start=50563304933836;end=50563304934304
    d=bytearray(gzip.decompress((base/'home.gz').read_bytes()))
    t=start;p=H;miss=[];linked=False;times=[];win=[];obs=[];trips=0
    while t<=end:
        old=cycle(d,z);road=cycle(d);u=t
        need((H in old)==(z in road)==(t==end)==linked)
        if u==end:need(len(road)==708 and road.index(z)==187)
        else:trips+=1
        near=min(max(abs(x),y,-1-y)for x,y,h in old)
        touched=False;before=d[:]
        for q in road:
            need(p==q);c=d[index(q)]
            if max(abs(q[0]),q[1],-1-q[1])>=27:obs.append([t,*q,c])
            if q==z:times.append(t)
            p=forward(d,q,True)
            if c in (0,4):
                now=z in cycle(d)
                if now and not linked:touched=True;clock=t
                linked=now
            t+=1
        need(p==H)
        if u<end and linked:
            win.append((u,len(road),clock));need(t==end)
        if len(road)==4 and touched:
            need(near==0 and not linked)
            r,rows=inspect(u,before);miss.append(u)
            print(u,'digits',r['digits'],'segments',r['lengths'],'kept',r['retained'],'next trip',r['trip'])
    need(miss==[start,start+16,start+64,start+360,start+384])
    need(trips==43 and times==[50563304934491] and win==[(end-12,12,end-10)])
    with (base/'outer.csv').open()as f:
        it=csv.reader(f);next(it);need(obs==[list(map(int,r))for r in it])
    print('43 preparation trips, 468 moves. Winning trip',win,'actual read',times,'physical outer reads',len(obs))
if __name__=='__main__':main()
