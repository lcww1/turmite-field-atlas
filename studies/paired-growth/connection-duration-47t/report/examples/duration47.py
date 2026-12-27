"""Liam Welsh, RLLLLRRRRR. Four controlled openings and a 4 by 6 experiment.
Python 3.10+. Input is the 23-trip eastern witness. No forecast files used.
"""
from pair46 import *
from collections import Counter
O=(44,3,1)
K=(39,-6,3)
F=(44,1,1)
def turn(c):return 1<=c<=4
def prepare():
    # Rebuild pre-opening boards from the natural and edited preceding trip.
    f,d=recovered()
    for a,b in [(1,1),(1,9),(9,1),(9,9)]:
        h=f.copy();h[cell(A)]=a;h[cell(B)]=b
        t,g,prior,visits,path=trace_window(h,one=True)
        check(not prior)
        for v in ([4,5]if a==b==1 else [4]):
            j=g.copy();j[cell(C)]=v
            end,_,events,_,_=trace_window(j,t)
            op,length=compact(events)
            p=H
            for k in range(op-t):p=step(j,p,True)
            check(p==O and j[idx(O)]==0)
            yield f'{a}{b}/{v}',op,j,length

def detours(path):
    # Chronological loop erasure using poses, not sites.
    simple=[];removed=[]
    for p in path:
        if p in simple:
            i=simple.index(p);removed.append(len(simple)-i);simple=simple[:i]
        simple.append(p)
    check(len(simple)+sum(removed)==len(path))
    return simple,removed
def trial(g):
    d=bytearray(g)
    check(O in ring(d) and Z not in ring(d) and d[idx(O)]==0)
    p=step(d,O,True)
    check(Z in ring(d))
    physical=[];graphs=[]
    # Membership is tested on every physical board. A cut at delay j
    # is caused by the departure at offset j, after the opening at 0.
    while True:
        orbit=ring(d)
        graphs.append(orbit)
        if Z not in orbit:break
        check(p!=H and len(physical)<128)
        c=d[idx(p)]
        physical.append((p,c));p=step(d,p,True)
    check(physical[-1][1]in(0,4))
    return physical,graphs
def key(j):return j%132-55,j//132-76
def aligned(h,k,s,t):
    # s and t are counts of moves already taken after the opening.
    x,L=trial(h);y,R=trial(k)
    check(all(Z in z for z in L[:s]+R[:t]))
    check(L[s:]==R[t:])
    check([p for p,c in x[s:]]==[p for p,c in y[t:]])
    f=h.copy();g=k.copy()
    for v,walk,skip in [(f,x,s),(g,y,t)]:
        p=step(v,O,True)
        for a,c in walk[:skip]:
            check(p==a and v[idx(p)]==c)
            p=step(v,p,True)
        check(p==walk[skip][0])
    # A finite sufficient certificate for the alignment lemma.
    sites={idx(p)for z in L[s:]for p in z}|{idx(p)for p,c in x[s:]}
    fuel=Counter(idx(p)for p,c in x[s:])
    diff={j for j in range(len(f))if f[j]!=g[j]}
    unsafe={j for j in diff if turn(f[j])!=turn(g[j])}
    check(not unsafe&sites)
    for j in diff & sites:
        check(all(turn((f[j]+q)%10)==turn((g[j]+q)%10)for q in range(fuel[j]+1)))
    return len(diff),sorted(map(key,unsafe)),len(sites),len(x)-s

def analyse():
    starts={};seen={};summary=[];traces=[]
    for label,op,d,n in prepare():
        w,o=trial(d)
        starts[label]=d;seen[label]=w
        path=[p for p,c in w];simple,loops=detours(path)
        check(n==len(path) and w[-1]==(K,4))
        summary.append(dict(case=label,opening=op,duration=n,cut=op+n,poses_after_erasure=len(simple),
                        detours=' '.join(map(str,loops)),removed=sum(loops)))
        for j,(p,c)in enumerate(w,1):
            traces.append(dict(case=label,offset=j,x=p[0],y=p[1],heading='NESW'[p[2]],read=c,connected_after=int(Z in o[j])))
    check([r['duration']for r in summary]==[34,46,58,74,70])
    a,b=seen['11/4'],seen['99/4']
    check([p for p,c in a[-17:]]==[p for p,c in b[-17:]])
    check(a[-18][0]!=b[-18][0])
    check(a[2]==((45,1,2),2) and b[2]==((45,1,2),0))
    check(b[4]==((44,2,0),5) and b[0]==((44,2,2),4))
    baseline=starts['19/4'];p0=ring(baseline);q0=ring(baseline,Z)
    check(len(q0)==32 and len([z for z in baseline if 0<=z<10])==20064)
    table=[];checks=[]
    for b in (5,6,7,8,9,0):
        variants={}
        for a in (1,2,3,4):
            d=baseline.copy();d[cell(A)]=a;d[cell(C)]=b
            check(ring(d)==p0 and ring(d,Z)==q0)
            w,o=trial(d);variants[a]=(d,w)
            c=w[-1][0];n=len(w)
            expect=(86 if a==4 else 90 if a==2 else (16 if a==1 else 0)+{5:58,6:60,7:46,8:42,9:38,0:34}[b])
            check(n==expect and c==(F if b==6 and a in (1,3)else K))
            if a in (1,3):
                check(w[10]==((45,1,2),a+2))
                check(w[11 if a==3 else 27][0]==(44,1,3))
                if b in (7,8,9,0):check(n==34+4*((10-b)%10)+16*(a==1))
            if a==2:check(sum(p[:2]==C for p,k in w)==1)
            if a==4:check(all(p[:2]!=C for p,k in w))
            if (a,b) in ((3,5),(3,7),(1,5)):
                case={(3,5):'19/4',(3,7):'11/5',(1,5):'91/4'}[a,b]
                check(w==seen[case])
            table.append(dict(a=a,b=b,duration=n,cut=c,read=w[-1][1]))
        f,x=variants[3];g,y=variants[1]
        check([p for p,c in x[:11]]==[p for p,c in y[:11]])
        check(x[11][0]!=y[11][0])
        m,hidden,coverage,left=aligned(f,g,11,27)
        check(m==13 and hidden==[(48,2)])
        checks.append(dict(b=b,skip3=11,skip1=27,sites=coverage,different=m,opposite_turn='48 2',
                           common_moves=left,duration3=len(x),duration1=len(y)))
    return summary,traces,table,checks

def main():
    import sys
    root=Path(__file__).resolve().parent
    for key,data in zip(('detours','cuts','grid','aligned'),analyse()):
        f=root/(key+'47.csv')
        if '--write'in sys.argv:
            with f.open('w',newline='')as out:
                w=csv.DictWriter(out,list(data[0]),lineterminator='\n');w.writeheader();w.writerows(data)
        with f.open()as inp:
            check(list(csv.DictReader(inp))==[{k:str(v)for k,v in row.items()}for row in data])
        if key=='detours':
            for r in data:print(r['case'],r['opening'],r['duration'],r['poses_after_erasure'],r['detours'])
        if key=='grid':
            for a in range(1,5):print('A',a,*[r['duration']for r in data if r['a']==a])
    print('Six alignments checked through their first cuts, including every intermediate home orbit.')
if __name__=='__main__':main()
