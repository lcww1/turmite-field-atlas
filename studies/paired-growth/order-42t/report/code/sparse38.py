"""Search a bounded class of exact visit ledgers at 34 trillion.
Every rejected edit has a necessary-condition failure. The others are open.
The additional earlier observed gate turns are deliberately withheld here.
"""
import sys,struct,subprocess
from pathlib import Path
from itertools import combinations
from collections import Counter
from gzip import decompress
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'examples'))
from resolve38 import (ix, solve, edit, common, field, at37, loadInterval, need, options, RIGHT,trip)
from race29 import dump
from observe import read
P=Path('report')
B=P/'data'
A=loadInterval(34)
Z=at37()
U=32738252714860
CP=field(U)
LIMIT=10**9
def allowed(x,y,m):
    j=ix(x,y);n=A[j];k=Z[j]-n;d=n%10
    # Same parity of departures forces same parity on each incident
    # edge by line recurrence, hence the same left-turn parity too.
    return (k>0 and n+m>=0 and (n+m)%10 in options(d,k)
            and ((d in (2,4))==((d+m)%10 in (2,4))))
def rows(c,r,n):
    for d in combinations(c[r],n):
        if len(dict(d))!=n:continue
        if not sum(m*(-1 if x%2 else 1) for x,m in d):
            yield {(x,r):m for x,m in d}
def alternatives():
    c={y:[(x,m) for x in range(-55,77) for m in (-4,-2,2,4)
            if allowed(x,y,m)]for y in range(76)}
    # At most four upper sites, at least two per occupied row.
    base=[]
    for n in (2,3,4):
        for d in rows(c,1,n):
            if (45,1)not in d:continue
            need(d[45,1]in (-2,-4))
            if sum(d.values())==0:yield d
            if n==2:base.append(d)
    for r in c:
        if r==1:continue
        for d in rows(c,r,2):
            for k in base:
                if sum(k.values())+sum(d.values())==0:yield k|d
def axis(d):
    return all(sum(m*(-1 if y%2 else 1)for (x,y),m in d.items() if x==z)==0
               for z,_ in d if z%2==0 and z)
def bad(f):return next(((p,b)for p,b,r in solve(f)if min(b)<0),None)
def screen():
    cnt=Counter();cases=[]
    for d in alternatives():
        n=len(d)*2;cnt[n,0]+=1
        if not axis(d):continue
        cnt[n,1]+=1
        if bad(edit(A,d)):continue
        cnt[n,2]+=1
        if common(CP,A,d) and bad(edit(CP,d)):continue
        cnt[n,3]+=1
        cases.append(d)
    summary=[dict(cells=n,base=cnt[n,0],axis=cnt[n,1],traffic=cnt[n,2],prior=cnt[n,3])
             for n in [4,6,8]]
    return summary,cases
def trips():
    buf=decompress((P/'reference/prior38.gz').read_bytes())
    for u,*g in struct.iter_unpack('<20065Q',buf):
        need(sum(g)==u)
        end,ev=trip(u,g)
        yield u,g,end,ev
def certify(d,fields):
    hits=[]
    for u,g,end,ev in fields:
        if not common(end,A,d) or common(g,A,d):continue
        diff=[]
        for t,(x,y,h),c,_ in ev:
            m=d.get((x,max(y,-1-y)),0)
            if RIGHT[c]!=RIGHT[(c+m)%10]:diff.append(t)
        need(diff)
        hits.append((u,u+len(ev),diff[-1],edit(end,d)))
    need(len(hits)==1)
    return hits[0]
def text(d):return ' '.join(f'{x}/{y}/{m}'for (x,y),m in sorted(d.items()))
def contradiction(t,g,z):
    # Independently derive the exhausted transition using a compass vector.
    budget={p:list(q)for p,q,edges in solve(g)}
    x,y=0,0;dx,dy=0,1
    compass=[(0,1),(1,0),(0,-1),(-1,0)]
    for k in range(1,int(z['steps'])+1):
        x-=dx;y-=dy;j=ix(x,y)
        need(g[j]>0)
        g[j]-=1;c=g[j]%10
        right=RIGHT[c]=='R'
        dx,dy=(-dy,dx)if right else(dy,-dx)
        h=compass.index((dx,dy));offset=(h-(x+y)%2)%4
        need(offset in (0,2))
        i=offset+int(right)
        budget[x,y][i]-=1
        if budget[x,y][i]<0:
            need((k,t-k,x,y,h,c,budget[x,y][i])==
                tuple(int(z[s])for s in ('steps','clock','x','y','h','colour','balance')))
            return
    raise ValueError("missing negative transition")

def main():
    fields=list(trips());summary,cases=screen()
    need(len(cases)==111 and len(fields)==19)
    print(summary,flush=True)
    dump(B,'traffic38',summary)
    rows=[]
    # Normal checks repeat the first million steps, including each short
    # contradiction. --deep checks every step of the longer negative results.
    check='--check'in sys.argv
    audit=check and '--deep' not in sys.argv
    saved=read(B/'inverse38.csv')if audit else None
    imports='--collect'in sys.argv
    if imports:
        external={int(j):s.strip() for k in (0,1) for row in Path(f'work/long{k}.log').read_text().splitlines()
              if row[:1].isdigit()for j,s in [row.split(' ',1)]}
        need(len(external)==len(cases))
    with subprocess.Popen(['work/peel38'],stdin=subprocess.PIPE,stdout=subprocess.PIPE)as proc:
        for i,d in enumerate(cases):
            u,t,last,start=certify(d,fields)
            meta=dict(index=i,upper_changes=text(d),home=u,end=t,prior_turn=last,prior_position=last-1)
            def step(cap):
                proc.stdin.write(struct.pack('<20066Q',t,cap,*start));proc.stdin.flush()
                return proc.stdout.readline().decode().strip()
            cols='test steps clock x y h colour balance'.split()
            row=step(10**6 if audit or imports else LIMIT)
            result=dict(zip(cols,row.split(','),strict=True))
            if imports or audit:
                known=(dict(zip(cols,external[i].split(','),strict=True)) if imports else
                       {k:saved[i][k]for k in cols})
                if int(known['steps'])<=10**6:need(known==result)
                else:
                    need(result['test']=='open' and int(result['steps'])==10**6)
                    need(int(known['steps'])<=LIMIT and int(known['clock'])==t-int(known['steps']))
                    if known['test']=='open':need(int(known['steps'])==LIMIT)
                result=known
            if result['test']=='transition':contradiction(t,start,result)
            else:need(result['test']=='open')
            rows.append(meta|result)
        proc.stdin.close();need(proc.wait()==0)
    dump(B,'inverse38',rows)
    print(Counter(v['test']for v in rows))
if __name__=='__main__':main()
