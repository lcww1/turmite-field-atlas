"""Short certificates for the two gates. Standard library only.
States are pre-read. A clock t in the trace is the number of completed moves.
Pass/fail here is about the supplied snapshots and the intervening visit counts.
"""
from balance37 import *
from gzip import decompress
from struct import iter_unpack
from collections import Counter
T=34*10**12
gates=((45,1),(45,-2))
def field(t):
    buf=decompress((R/'resolve38.gz').read_bytes())
    rows=dict((u,list(q))for u,*q in iter_unpack('<20065Q',buf))
    need(len(rows)==8 and sum(rows[t])==t)
    return rows[t]
def at37():
    z=[n for n,_ in iter_unpack('<QQ',(R/'start37.bin').read_bytes())]
    need(sum(z)==37*10**12)
    return z
def trip(u,g):
    a=g.copy();p=H;out=[]
    for t in range(u,u+2*SIZE):
        j=cells(p);need(j>=0)
        c=a[j]%10;a[j]+=1
        v=step(p,c);out.append((t,p,c,v))
        if v==H:return a,out
        p=v
    raise ValueError("no return")
def solve(a):
    """At even parity inputs A,B are N,S and outputs O,P are E,W.
    At odd parity use E,W and S,N. Return (AL,AR,BL,BR), then edges
    on west, east, south and north sides. Signed results expose defects.
    """
    f={}
    for j,n in enumerate(a):
        x,y=loc(j);l=f.get((x-1,y),(0,0))[0];b=f.get((x,y-1),(0,0))[1]
        r=n-l;u=n-b;f[x,y]=r,u
        need((x<76 or r==0)and(y<75 or u==0))
        i,o=(l,b)if (x+y)%2 else (b,r)
        nl=n//10*4+max(0,min(4,n%10-1))
        k=i+nl-o
        need(k%2==0)
        v=k//2
        yield (x,y),(v,i-v,nl-v,n-i-nl+v),(l,r,b,u)
def edit(a,d):
    f=a.copy()
    for (x,y),m in d.items():
        for yy in (y,-1-y):f[ix(x,yy)]+=m
    return f
def common(a,b,d):
    for (x,y),m in d.items():
        for v in (y,-1-y):
            k=ix(x,v);n=b[k]-a[k]
            if n<0 or a[k]+m<0 or (a[k]+m)%10 not in options(a[k]%10,n):return False
    return True
def traffic():
    a=loadInterval(34);b=at37()
    d8={s:m for s,m in delta.items()if s[1]>=0}
    d4={(-43,1):2,(45,1):-2}
    for d in (d4,d8):
        need(sum(d.values())==0 and common(a,b,d))
        need(all(a[ix(*s)]<b[ix(*s)]for s in d))
        need(all(edit(a,d)[ix(*z)]%10==7 for z in gates))
    field8={p:(k,e)for p,k,e in solve(edit(a,d8))}
    need(field8[44,0][1][2:]==(-2,48))
    counts={p:(k,e)for p,k,e in solve(edit(a,d4))}
    need(all(min(q)>=0 for q,_ in counts.values()))
    need(counts[-43,0]==((2,0,2,2),(2,4,2,4)))
    # The edited ending uniquely determines each earlier event on a
    # common suffix. Turn agreement is tested PER VISIT at all changed
    # sites. Last-write clocks are not part of the dynamics.
    u=32738252714860
    g=field(u);need(common(g,a,d4))
    end,z=trip(u,g);v,y=trip(u,edit(g,d4))
    need(v==edit(end,d4) and [(p,w)for _,p,c,w in z]==[(p,w)for _,p,c,w in y])
    need(y[605]==(32738252715465,(-43,0,1),5,(-43,-1,2)))
    # Explicitly check both target labels at every state of the earlier trip.
    measured=bytearray.fromhex(json.loads((R/'west36.json').read_text())['digits'])
    for d,label in [({},'W'),(d4,'C')]:
        s=bytearray(k%10 for k in edit(list(measured),d));p=H
        for i in range(349):
            if i==0 or c in (0,4):ring=loop(s,H)
            tag=('C'if C in ring else '')+('W'if W in ring else '')
            need(tag==(label if i in times[0]+times[1]else ''))
            if i==348:break
            j=cells(p);c=s[j];s[j]=(c+1)%10;p=step(p,c)
        need(p==H)
    print('Eight-cell control needs -2 crossings. Four-cell control forbids a forced turn at',y[605][0])
def prior():
    a=loadInterval(34);b=at37()
    found={v:[]for v in gates}
    for u in (31797232740288,31797232740796,32738252713760,32738252714860):
        g=field(u);end,ev=trip(u,g)
        for t,p,c,w in ev:
            v=p[:2]
            if v not in found:continue
            j=ix(*v)
            need(end[j]==g[j]+1 and RIGHT[c]=='R')
            found[v].append((t,g[j],p,w))
    domain=options(9,2);need(domain==[5,6,7,8,9])
    filters=[[c for c in domain if RIGHT[(c-i)%10]=='R']for i in range(1,5)]
    need(filters==[domain[i:]for i in range(1,5)])
    for k,v in enumerate(gates):
        j=ix(*v);q=found[v]
        need([n for _,n,_,_ in q]==list(range(a[j]-4,a[j])) and b[j]-a[j]==2)
        need(q[0][0]==31797232740538+k*7)
        need([c for c in domain if RIGHT[(c+2)%10]=='L']==filters[3]==[9])
        print(v,'fourth previous R',q[0][0],'clock and prior counts',[(t,n)for t,n,p,w in q])
    # Tight local suffix for positions. Change 9 to 8 at the 34T
    # checkpoint. The last three earlier and two subsequent turns match.
    # At depth four a reversed incoming direction plus L instead of R
    # preserves the outgoing pose. One more preceding position separates.
    for v,q in found.items():
        t,n,p,w=q[0]
        x,y,h=p;alt=(x,y,(h+2)%4)
        need(step(p,5)==w==step(alt,4))
        need(options(5,6)==[5] and 5 in options(6,5))
        def previous(z):
            x,y,h=z
            return x-(h==1)+(h==3),y-(h==0)+(h==2)
        need(previous(alt)!=previous(p))
        print('Earlier separating position',t-1,previous(p),'versus',previous(alt))
    print('Prior right-turn filters at depths 1 to 4',filters)
    return found
def forward():
    a=at37();evs=[]
    for u in [37034201190776,37034201191148,37036964576520,37036964576908]:
        g=field(u);end,ev=trip(u,g)
        if u==37036964576520:
            need(all(a[ix(*p)]==g[ix(*p)]==41 for p in gates))
            need(len(ev)==388)
            evs=ev
    both=[e for e in evs if e[1][:2]in gates]
    need(both==[(37036964576710,(45,1,2),1,(46,1,1)),(37036964576717,(45,-2,3),1,(45,-3,2))])
    g=field(37036964576520)
    for flags,cut in [((True,False),190),((False,True),197),((True,True),190)]:
        q=g.copy()
        for v,f in zip(gates,flags):
            if f:q[ix(*v)]-=2
        p=H
        for i in range(cut+1):
            j=cells(p);c=q[j]%10;q[j]+=1
            need(p==evs[i][1]);p=step(p,c)
            need((p==evs[i][3])==(i<cut))
        print('Right gates',flags,'first changed position',evs[i][0]+1,'observed',evs[i][3],'control',p)
    return both
if __name__=='__main__':
    prior();traffic();forward()
