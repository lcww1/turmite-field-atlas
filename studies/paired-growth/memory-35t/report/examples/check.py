"""A finite filter, a path-by-path test, and a separate blank-start replay."""
from itertools import permutations,product
from collections import Counter
from pathlib import Path
import csv,json
import blank35 as blank
from links32 import cycle,compress,H,opposite,initial
from blank35 import must,move,turn
here=Path(__file__).resolve().parent
C=(44,0,2)
def planar(p):
    # cyclic order: out 0, in 0, out 1, in 1 ... up to reversal
    chords=[sorted((2*i,2*j+1))for i,j in enumerate(p)]
    return not any(a<c<b<d for (a,b),(c,d) in product(chords,repeat=2))
def mirror(p):
    return all(p[3-x]==3-i for i,x in enumerate(p))
def layouts():
    first=list(filter(planar,permutations(range(4))))
    geom=list(filter(mirror,first))
    upper={''.join(map(str,p))+str(i) for p in geom for i in range(5)
       if i<2 or i==4 or p[i]<2}
    must([len(first),len(geom),len(upper)]==[14,6,23])
    return upper
def graph(key):
    i=int(key[4]);p=[4+int(c)for c in key[:4]]+[8]
    p[i],p[4]=p[4],p[i]
    return [1,2,3,0]+p
def path(key,m):
    succ=graph(key);j=0;out=[]
    for _ in range(9):
        k=j^4 if m>>(j%4)&1 else j
        out.append(k);j=succ[k]
        if j==0:return ()
        if j==8:return tuple(out)
    raise ValueError("permutation lost")
def predict(key,m):
    return [path(key,m&k) for k in (1,3,7,15)]
def word(paths):return ''.join(str(int(bool(p)))for p in paths)
def inspect(d,target=C):
    home=cycle(d,H);must(len(home)==4 and target not in home)
    nodes=home+[opposite(p)for p in home]+[target]
    jumps=compress(d,set(nodes))
    nxt=[nodes.index(jumps[p][0])for p in nodes]
    i=nxt.index(8)-4
    a=nxt[4:];a[i]=a[4]
    key=''.join(str(k-4)for k in a[:4])+str(i)
    must(nxt==graph(key))
    return key,home,nodes,jumps
def replay(d,target=C):
    key,home,nodes,jumps=inspect(d,target)
    f=bytearray(d);m=0;raw=[]
    for p in home:
        x,y,_=p;c=initial(f,p)
        if c in (0,4):m|=1<<home.index(p)
        f[132*(y+76)+x+55]=(c+1)%10
        seq=cycle(f,H)
        raw.append(seq[:seq.index(target)] if target in seq else [])
    routes=predict(key,m)
    must(m in (0,6,9,15))
    for k,(steps,seq) in enumerate(zip(routes,raw)):
        must(sum(jumps[nodes[j]][1] for j in steps)==len(seq))
        if seq:
            new=m&((2<<k)-1)
            labels=tuple(nodes.index(p)^(4 if new>>(nodes.index(p)%4)&1 else 0)for p in seq if p in nodes)
            must(labels==steps)
    must(not raw[-1] or all(x==raw[-1]for x in raw if x))
    return key,m,word(routes),tuple(map(len,raw))
def field(cells,s,m):
    d=bytearray(20064)
    for x,y in cells:
        must(-55<=x<=76 and 0<=y<76)
        for j in (y,-1-y):d[132*(j+76)+x+55]=1
    for x,k in ((0,1),(s,2)):
        must(turn(initial(d,(x,0,0)))==s)
        for j in (0,-1):
            d[132*(j+76)+x+55]=(4 if m&k else 1) if s==-1 else (0 if m&k else 5)
    return d
def main():
    allkeys=layouts();valid=allkeys-{'10321'}
    must(len(valid)==22)
    fields=json.loads((here/'fields35.json').read_text())
    freq=Counter()
    for key,m in product(sorted(allkeys),(0,6,9,15)):
        routes=predict(key,m);w=word(routes)
        if key in valid:freq[w]+=1
        if routes[-1]:
            must(w in ('1111','0111') and all(r==routes[-1] for r in routes if r))
        if key not in valid:continue
        for s in (-1,1):
            tests=fields[str(s)]
            must(set(tests)==valid)
            d=field(tests[key],s,m)
            must(replay(d)[:3]==(key,m,w))
    print("22 centre layouts, 44 fields, 176 physical tests",dict(sorted(freq.items())))
    seen=blank.run()
    must(set(seen)==blank.catalogue() and len(seen)==312 and max(seen.values())==3_088_076)
    with (here/'first35.csv').open() as f:
        must(list(csv.reader(f))==[['turn','permutation','u','v','phase','first']]+
             [[str(x)for x in (*z,t)]for z,t in seen.items()])
    print("First occurrences from blank",len(seen),max(seen.values()))
if __name__=='__main__':main()
