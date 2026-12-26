"""A minimum set of indexed turn comparisons in the recent window."""
from sparse38 import *
from functools import lru_cache
from collections import defaultdict
def main():
    z=[r for r in read(B/'inverse38.csv')if r['test']=='open']
    ids=[int(r['index'])for r in z];need(len(set(ids))==103)
    clock={}
    for r in read(P/'reference/turns38.csv'):
        x,y,n,t,h,c,prev=map(int,r.values());k=ix(x,y)
        need(U<=t<34*10**12 and 0<n<=A[k]-CP[k] and c==(A[k]-n)%10)
        if n>1:need(clock[x,y,n-1][3]==t)
        need((x,y,n)not in clock);clock[x,y,n]=(t,h,c,prev)
    sep=defaultdict(set);opts={}
    for i,row in zip(ids,z):
        q=set()
        for term in row['upper_changes'].split():
            x,y,v=map(int,term.split('/'));k=ix(x,y)
            if (x,y)==(45,1):need(v==-2)
            for n in range(1,A[k]-CP[k]+1):
                t,h,c,_=clock[x,y,n]
                need(n<=A[k]+v)
                if RIGHT[c]!=RIGHT[(c+v)%10]:
                    sep[x,y,n].add(i);q.add((x,y,n))
        need(q);opts[i]=q
    keys=sorted(sep);code={k:j for j,k in enumerate(keys)}
    @lru_cache(None)
    def cover(left):
        if not left:return ()
        i=min(left,key=lambda j:(len(opts[j]),j))
        return min(((k,)+cover(left-sep[k])for k in sorted(opts[i])),key=len)
    best=cover(frozenset(ids))
    packed=[];owner={}
    for i in sorted(ids,key=lambda j:(len(opts[j]),j)):
        if not opts[i].intersection(owner):
            packed.append(i)
            for k in opts[i]:owner[k]=i
    need(len(packed)==len(best)==36 and len(keys)==66)
    need(set.union(*(sep[k]for k in best))==set(ids))
    need(all(len(sep[k].intersection(packed))<=1 for k in sep))
    qs=[]
    for k in keys:
        t,h,c,_=clock[k];x,y,n=k
        qs.append(dict(key=code[k],x=x,y=y,depth=n,clock=t,heading=h,turn=RIGHT[c],
                 excludes=len(sep[k]),chosen=int(k in best),owner=owner.get(k,'')))
    cert=[dict(edit=i,packed=int(i in packed),questions=' '.join(str(code[k])for k in sorted(opts[i])))for i in ids]
    dump(B,'questions38',qs);dump(B,'packing38',cert)
    lean='def table : List (Nat × List Nat) := [\n  '+',\n  '.join(f'({i}, {[code[k]for k in sorted(opts[i])]})'for i in ids)+']\n'
    lean+=f'def selected : List Nat := {sorted(code[k] for k in best)}\n'
    lean+=f'def witnesses : List Nat := {packed}\n'
    lean+=f'def owners : List Nat := {[owner.get(k,999)for k in keys]}\n'
    mod=P/'lean/Cover38.lean'
    if '--make'in sys.argv:mod.write_text(mod.read_text().replace('-- INSERT TABLE',lean))
    need(lean in mod.read_text())
    print(len(ids),'edits,',len(keys),'discriminating turns,',len(best),'sufficient,',len(packed),'necessary.')
if __name__=='__main__':main()
