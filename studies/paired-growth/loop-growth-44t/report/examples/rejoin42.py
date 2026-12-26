"""First opening in 41–42 trillion. No dependencies outside this directory.
Stable, frozen-board interventions only. A physical trip is never edited.
"""
from order42 import split, cycle, idx, H, opposite, step, need, Path, decompress
from collections import Counter
T=41149376640652
E=(41,0,1)
REQUIRED=[5,13,16,18,21,36,42,87,105,108,124,130,136]

def board():
    d=bytearray(decompress(Path(__file__).with_suffix('.gz').read_bytes()))
    need(len(d)==20064 and max(d)<=9)
    return d

def mirror_site(v):
    x,y,_=v
    return (x,max(y,-1-y))

def cut(d,g,H,A,tags,j):
    # g is the default map. At every pair except j, also admit the old
    # successor from d, even if these choices are mutually inconsistent.
    todo=[H];seen=set()
    while todo:
        v=todo.pop()
        if v in seen:continue
        seen.add(v);todo.append(step(g,v))
        if tags.get(mirror_site(v),0) not in (0,j):
            todo.append(step(d,v))
    return seen

def certificate(d,g,tags,sites,A):
    cuts={}
    for tag in sorted(tags.values()):
        reachable=cut(d,g,H,A,tags,tag)
        if A not in reachable:cuts[tag]=reachable
    need(list(cuts)==REQUIRED)
    # Include every tail of every secondary switch, plus the two targets.
    # Collapse chains on which all choices agree. Encode which of the
    # cuts contain a node in the low 13 bits of its unique identifier.
    keys=[H,A]+sorted(sites-{H,A})
    code={v:(i<<13)+sum((v in s)<<k for k,s in enumerate(cuts.values()))
          for i,v in enumerate(keys)}
    need(len(set(code.values()))==len(code) and code[H]==8191 and code[A]==8192)
    def skip(v):
        seen=set()
        while v not in code:
            need(v not in seen and mirror_site(v) not in tags)
            seen.add(v);v=step(g,v)
        return code[v]
    rows=[]
    for v in keys:
        tag=tags.get(mirror_site(v),0)
        normal=skip(step(g,v))
        old=skip(step(d,v)) if tag else normal
        rows.append((code[v],tag,normal,old))
    for i,tag in enumerate(cuts):
        for x,j,y,z in rows:
            need((x^y)&(1<<i)==0 and (tag==j or (x^z)&(1<<i)==0))
    # Direct upper bound, independent of the compressed system.
    trial=g.copy()
    for (x,y),j in tags.items():
        if j in cuts:
            for w in (x,y,0),(x,-1-y,0):trial[idx(w)]=d[idx(w)]
    path=cycle(trial);need(A in path)
    witness=[code[v] for v in path[:path.index(A)+1]if v in code]
    arcs={x:(z if j in cuts else y)for x,j,y,z in rows}
    need(all(arcs[x]==y for x,y in zip(witness,witness[1:])))
    return trial,rows,witness

def data(rows,witness):
    return ("""-- Derived by examples/rejoin42.py. Low 13 bits encode 13 cut labels.
-- (source, upper switch offset or 0, default target, restored target)
namespace Rejoin42
abbrev Edge := Nat × Nat × Nat × Nat
def graph : List Edge := [
  """+',\n  '.join(str(r)for r in rows)+']\n'+
        'def required : List Nat := '+str(REQUIRED)+'\n'+
        'def route : List Nat := '+str(witness[1:])+'\nend Rejoin42\n')

def check(d):
    P=cycle(d);n=len(P);i=n//2-1;A,B=P[i:i+2]
    a,b=opposite(A),opposite(B)
    need(n==276 and i==137 and A==E and B==(41,-1,2))
    Q=cycle(d,b);need(len(Q)==28 and Q.index(a)==3)
    f,sw=split(P,d)
    need(len(sw)==64 and i in sw and i+1 in sw)
    sites={P[j]for j in sw}
    V=sites|{opposite(v)for v in sites}
    need(len(V)==128 and len(V-set(P+Q))==50)
    tags={P[j][:2]:j for j in sw if j<i}
    need(0 not in tags.values() and len(tags)==31)
    expected={(x,-1-y) for x,y in tags}
    need(expected=={P[j][:2]for j in sw if j>i+1})
    def decompose(g):
        seen=set();components=0
        for v in sorted(V):
            if v in seen:continue
            L=cycle(g,v);need(not seen.intersection(L))
            seen.update(L);components+=1
        return seen,components
    D,c=decompose(d);need(c==26 and len(D)==568)
    # Physical order at the opening, before and after each of the two reads.
    p=H;g=d.copy()
    for j in range(i+2):
        if j in (i,i+1):
            need(p==P[j] and g[idx(p)]==0)
            need((len(cycle(g)),a in cycle(g))==((400,False) if j==i else (428,True)))
        p=step(g,p,True)
    need(len(cycle(g))==424 and len(cycle(g,a))==4 and a not in cycle(g))
    need(cycle(g,B)==[B]+Q[1:4]==cycle(f,B))
    middle=f.copy()
    for v in A,B:middle[idx(v)]=d[idx(v)]
    need(decompose(middle)==(D,40) and decompose(f)==(D,40))
    need(cycle(middle,A)==[A,B,(40,-1,3),(40,0,0)])
    need(cycle(middle,b)==Q and len(cycle(middle))==28)
    need(cycle(middle)==cycle(f) and A not in cycle(f) and len(cycle(f,A))==28)
    # This four-cycle uses no secondary site. It survives EVERY allowed edit.
    need(all(mirror_site(v) not in tags for v in cycle(f,B)))
    secondary={v for v in V if mirror_site(v) in tags}
    pre,_,_=certificate(d,middle,tags,secondary,A)
    post,rows,witness=certificate(d,f,tags,secondary,A)
    need(len(cycle(pre))==268 and len(cycle(post))==292)
    need(cycle(post,B)==cycle(f,B) and a not in cycle(post))
    return data(rows,witness)

if __name__=='__main__':
    text=check(board())
    print('Home',T,'opening',T+137,'separation',T+138)
    print('Physical switches: 400 + 28 -> 428 -> 424 + 4. Final home 28.')
    print('Required paired restorations for home to reach (41,0,E):',REQUIRED)
    print('With these alone: 268 before middle pair, 292 after. (41,0,W) stays in the four-cycle.')
