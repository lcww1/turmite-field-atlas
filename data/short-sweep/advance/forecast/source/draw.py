"""Generate disjoint palettes and phase allocations without simulation data."""
import csv,hashlib,itertools,sys
def phases(s):
    for k in range(len(s)):
        u=s[k:]+s[:k];mir=int(u[0]=='R')
        yield k,mir,u.translate(str.maketrans('LR','RL')) if mir else u
def draw(n=17):
    out=[]
    for parts in itertools.product('LR',repeat=n-1):
        s='L'+''.join(parts)
        if 'R' not in s:continue
        p=list(phases(s))
        if s!=min(w for _,_,w in p):continue
        assert len(set(w for _,_,w in p))==17
        out.append((hashlib.sha256(('blank-palette-20261216-v1:'+s).encode()).hexdigest(),s,p))
    assert len(out)==3855
    kept=[r for r in sorted(out) if all(not w.startswith('LLRLRRLLL') for _,_,w in r[2])]
    print(len(out),len(kept),file=sys.stderr)
    wr=csv.writer(sys.stdout,lineterminator='\n');wr.writerow('panel rank cycle phase mirrored rule'.split())
    old=list(csv.DictReader(open("plans/previous.csv")))
    assert [r["rule"] for r in old]==[w for _,s,p in kept[:384] for _,_,w in p]
    assert not {r["cycle"] for r in old} & {s for _,s,_ in kept[384:1088]}
    for rank,(_,s,p)in enumerate(kept[384:1088], start=384):
        for k,mir,w in p:wr.writerow(['train' if rank<576 else 'test',rank,s,k,mir,w])
if __name__=='__main__':draw()
