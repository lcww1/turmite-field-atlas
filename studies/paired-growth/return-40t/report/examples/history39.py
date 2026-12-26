"""RLLLLRRRRR. Check 540 indexed questions and a shifted-clock counterexample.
Usage: python3 history39.py (Python 3.10+, no packages).
Clocks are pre-read. The boundary stream from the measured trajectory is input.
"""
import csv,struct,hashlib
from pathlib import Path
from gzip import decompress
from resolve38 import need,ix,RIGHT,edit,solve,loadInterval
root=Path(__file__).resolve().parent
def read(name):
    with (root/(name+'.csv')).open()as f:return list(csv.DictReader(f))
def edits():
    return {int(r['index']):{(x,y):m for x,y,m in (map(int,s.split('/'))for s in r['upper_changes'].split())}
        for r in read('inverse38')if r['test']=='open'}
def windows():
    d=edits();a=loadInterval(34)
    packed={int(r['edit']) for r in read('packing39')if int(r['packed'])}
    need(len(packed)==36 and len(d)==103)
    batches={'A':[],'B':[],'gate':[]};z=[];clock=[]
    for j,row in enumerate(read('questions39')):
        t,x,y,c,n=map(int,[row[k]for k in ['t','x','y','c','depth']])
        need(int(row['key'])==j and (a[ix(x,y)]-n)%10==c)
        need(all(a[ix(x,y)]+w.get((x,max(y,-1-y)),0)>=n for w in d.values()))
        s={i for i,w in d.items()if RIGHT[c]!=RIGHT[(c+w.get((x,max(y,-1-y)),0))%10]}
        need(s==set(map(int,row['exclusions'].split())))
        need(len(s&packed)<=1 or len(s)==103)
        if row['batch']:batches[row['batch']].append(j)
        z.append(s);clock.append(t)
    need(len(z)==540 and all(x>y for x,y in zip(clock,clock[1:])))
    need([j for j,s in enumerate(z)if len(s)==103]==batches['gate']==[344,345,346,347])
    for name,cut in [('A',179),('B',208)]:
        v=batches[name]
        need(len(v)==36 and max(v)==cut and set.union(*(z[j]for j in v))==set(d))
    need([j for j in range(209)if 11 in z[j]]==[179,208])
    need([j for j in range(540)if 4 in z[j]]==[93,94,344,345,346,347])
    print('Minimum number of distinct questions, by required multiplicity.')
    for r in read('windows39'):
        a,b=int(r['lo']),int(r['hi'])
        u=sum(j<a for j in batches['gate'])
        m=sum(1 for s in z[:b]if int(r['witness'])in s)
        need(int(r['least_start'])==(clock[b]+1 if b<540 else 31*10**12))
        need(int(r['last_start'])==(clock[a-1]if a else 34*10**12))
        need(u==int(r['universal'])==sum(j<b for j in batches['gate']))
        need(m==int(r['capacity'])==u+int(a>=180)+int(a>=209))
        prices=[str(36*k-35*min(k,u))if k<=m else '-'for k in range(1,8)]
        need(prices==[r['k'+str(k)]for k in range(1,8)])
        print(r['least_start'],'to',r['last_start'],*prices)
def witness():
    s=decompress((root/'cut27.gz').read_bytes())
    r,lo,top,n=struct.unpack_from('<iQQI',s)
    need(r==27 and top==34*10**12)
    it=iter(s[64+160512:])
    a=loadInterval(34);b=edit(a,edits()[9])
    budget={p:list(v)for p,v,e in solve(b)}
    def segment(g,x,y,h,t,track):
        while True:
            i=x-(h==1)+(h==3);j=y-(h==0)+(h==2)
            if max(abs(i),j,-1-j)<r:return (x,y,h),t
            x,y=i,j;k=ix(x,y);g[k]-=1;t-=1
            need(g[k]>=0)
            c=g[k]%10;right=RIGHT[c]=='R'
            h=(h+(-1 if right else 1))%4
            if track:
                q=h-(x+y)%2+int(right)
                budget[x,y][q]-=1
                if budget[x,y][q]<0:
                    raise StopIteration((t,x,y,h,c,budget[x,y][q]))
    base=top;delta=0
    for leg in range(n):
        h,q=divmod(next(it),2*r)
        x,y=[(q+1-r,-r),(1-r,q-r),(q+1-r,r-1),(r-1,q-r)][h]
        gap=0;bits=0
        while True:
            c=next(it);gap+=(c&127)<<bits;bits+=7
            if c<128:break
        end=base-gap
        p,base=segment(a,x,y,h,end,False)
        try:z,t=segment(b,x,y,h,end+delta,True)
        except StopIteration as exc:
            need(exc.value==(32738252715474,-43,-1,2,5,-1))
            need(leg==182303 and delta==8 and end==32738252715943)
            print('Edit 9 exhausted a directed transition at',exc.value,'after',leg,'aligned excursions.')
            return
        need(p==z)
        delta=t-base
    raise ValueError('expected failure absent')
if __name__=='__main__':windows();witness()
