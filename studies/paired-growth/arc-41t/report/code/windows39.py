"""Historical turns indexed by cell and distance in visits from 34T.
A column is a question. Its support is the set of fixed edits it excludes.
"""
from sparse38 import *
from collections import defaultdict
from functools import lru_cache
import csv
ED={int(r['index']):{(x,y):m for x,y,m in (map(int,s.split('/'))for s in r['upper_changes'].split())}
    for r in read(P/'reference/inverse38.csv')if r['test']=='open'}
ALL=frozenset(ED)
SITES={(x,v)for d in ED.values()for x,y in d for v in (y,-1-y)}
need(len(ALL)==103 and len(SITES)==226 and all(d[45,1]==-2 for d in ED.values()))
def hits(x,y,c):
    return frozenset(i for i,d in ED.items() if RIGHT[c]!=RIGHT[(c+d.get((x,max(y,-1-y)),0))%10])
def extract():
    from observe import records,board
    current={};logs=[]
    for j in (32,33,34):
        folder,=Path('..').glob(f'access-{j}T-*/report/raw')
        seq=list(records(folder/'walk'));a,b=seq[0],seq[-1]
        need(a['t']==(j-1)*10**12 and b['t']==j*10**12)
        before,after=[{p:(n,t-1)for p,(n,t) in board(q,last=True).items()}for q in (a,b)]
        if j==32:board31=before
        for x,y in sorted(SITES):
            if j==32:current[x,y]=before[x,y]
            need(current[x,y]==before[x,y])
        with (folder/'walk.outer').open()as f:
            next(f)
            for line in f:
                t,x,y,h,c,prev,u=map(int,line.split(','))
                if (x,y)not in current:continue
                n,stamp=current[x,y];need(stamp==prev and n%10==c,str((n,stamp,t,x,y,h,c,prev)))
                current[x,y]=n+1,t
                logs.append(dict(t=t,x=x,y=y,h=h,c=c,previous=prev,home=u,depth=A[ix(x,y)]-n))
        need(all(after[p]==current[p]for p in current))
    need(all(A[ix(*p)]==current[p][0]for p in current))
    dump(P/'reference','indexed39',logs[::-1])
    anchors=[]
    for x,y in sorted(SITES):
        p=x,y
        anchors.append(dict(x=x,y=y,n31=board31[p][0],last31=board31[p][1],
                            n34=current[p][0],last34=current[p][1]))
    dump(P/'reference','anchors39',anchors)
def indexed():
    rec={(x,y):(n,u,v,t)for x,y,n,u,v,t in(map(int,k.values())for k in read(P/'reference/anchors39.csv'))}
    need(set(rec)==SITES)
    now={p:v[2:]for p,v in rec.items()};end=34*10**12
    out=[]
    for row in read(P/'reference/indexed39.csv'):
        t,x,y,h,c,prev,u,n=map(int,row.values());p=x,y
        v,last=now[p]
        need(31*10**12<=u<=t<end and t==last and h%2==(x+y)%2 and 0<=h<4)
        need(n==A[ix(*p)]-v+1 and (v-1)%10==c and all(v+d.get((x,max(y,-1-y)),0)>0 for d in ED.values()))
        now[p]=v-1,prev;end=t
        out.append((t,x,y,h,c,n,u,hits(x,y,c)))
    need(all(now[p]==v[:2]and v[2]==A[ix(*p)]for p,v in rec.items()))
    return out
def minimum(keys,ids=ALL):
    opts={i:[] for i in ids}
    for j,s in enumerate(keys):
        for i in s:
            if i in ids:opts[i].append(j)
    if any(not q for q in opts.values()):return None,None
    @lru_cache(None)
    def cover(left):
        if not left:return ()
        i=min(left,key=lambda j:(len(opts[j]),j))
        return min(((k,)+cover(left-keys[k])for k in opts[i]),key=len)
    best=cover(ids)
    packed=[];owner={}
    for i in sorted(ids,key=lambda j:(len(opts[j]),j)):
        if not owner.keys()&set(opts[i]):
            packed.append(i);owner.update(dict.fromkeys(opts[i],i))
    return best,packed

def certificate():
    v=indexed()
    # A set of 36 alternatives, no two of which any ordinary question excludes together.
    ordinary=list(dict.fromkeys(r[-1]for r in v if r[-1]and r[-1]!=ALL))
    _,w=minimum(ordinary)
    need(len(w)==36 and all(len(set(w)&s)<=1 for s in ordinary))
    batches=[];used=set()
    for limit in (180,209):
        choices={s:j for j,(*_,s)in reversed(list(enumerate(v[:limit])))if j not in used and s}
        seq=list(choices);a,b=minimum(seq)
        batch=sorted(choices[seq[j]]for j in a)
        need(len(batch)==36 and max(batch)==limit-1)
        batches.append(batch);used.update(batch)
    uni=[j for j,r in enumerate(v)if r[-1]==ALL]
    need(uni==[344,345,346,347] and len(v)==540)
    table={i:[j for j,r in enumerate(v)if i in r[-1]]for i in sorted(ALL)}
    ordinaryKey=[j for j,r in enumerate(v)if r[-1]and r[-1]!=ALL]
    need([j for j in table[11]if j<209]==[179,208])
    need([j for j in table[4]if j not in uni]==[93,94])
    qs=[dict(key=j,t=t,x=x,y=y,h=h,c=c,depth=n,home=u,turn=RIGHT[c],excludes=len(g),
        batch='gate'if g==ALL else 'A'if j in batches[0]else 'B'if j in batches[1]else '',
        exclusions=' '.join(map(str,sorted(g))))for j,(t,x,y,h,c,n,u,g)in enumerate(v)]
    dump(B,'questions39',qs)
    rows=[dict(edit=i,packed=int(i in w),questions=' '.join(map(str,t)))for i,t in table.items()]
    dump(B,'packing39',rows)
    compact=lambda keys:'[\n  '+',\n  '.join(f'{table[i]}'for i in keys)+']'
    lean='def packed : List Row := '+compact(w)+'\n'
    lean+='def others : List Row := '+compact(sorted(ALL-set(w)))+'\n'
    lean+='def table : List Row := packed ++ others\n'
    lean+=f'def gate : Row := {uni}\ndef left : Row := {batches[0]}\ndef right : Row := {batches[1]}\n'
    edges=[0,180,209]+[j+1 for j in uni]+[541]
    chart=[];cert=[]
    for z,(lo,hi) in enumerate(zip(edges,edges[1:])):
        u=max(0,z-2);i=11 if z<2 else 4
        levels=[[q]for q in uni[:u]]+batches[:min(2,z)]
        need(sum(j<hi-1 for j in table[i])==z)
        need(len(levels)==z)
        cert.append(f'⟨{lo}, {hi-1}, {u}, {table[i]}, {levels}⟩')
        r=dict(least_start=31*10**12 if hi==541 else v[hi-1][0]+1,
               last_start=v[lo-1][0] if lo else 34*10**12,
               lo=lo,hi=hi-1,universal=u,capacity=z,witness=i)
        for k in range(1,8):
            plan=sum(levels[:k],[])
            if k<=z:
                need(len(set(plan))==len(plan)==36*k-35*min(u,k) and max(plan)<lo)
                need(min(len(set(q)&set(plan))for q in table.values())>=k)
            r[f'k{k}']=len(plan)if k<=z else '-'
        chart.append(r)
    dump(B,'windows39',chart)
    lean+='def regions : List Region := [\n  '+',\n  '.join(cert)+']\n'
    p=P/'lean/Windows39.lean'
    if '--make'in sys.argv:p.write_text(p.read_text().replace('-- INSERT DATA',lean))
    need(lean in p.read_text())
    print(len(v),'indexed questions,',len(ordinaryKey),'ordinary discriminating,',len(uni),'universal')
    print('Two disjoint covers of 36. Maximum multiplicity six.')
if __name__=='__main__':certificate()
