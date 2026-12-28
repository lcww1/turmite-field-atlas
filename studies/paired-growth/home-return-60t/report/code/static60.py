"""Apply Survival55.exactDelay at each recorded opening, using only that board."""
from cohort47 import *
from collections import defaultdict
def witness(d,head,z):
    joined=ring(d);prefix=joined[:joined.index(z)];S=joined[joined.index(head):]if head!=H else []
    check(z not in S and z not in prefix and set(S).isdisjoint(prefix) and H not in S)
    check(len(set(S))==len(S))
    sites={idx(v)for v in prefix}
    shared=[(i,v,d[idx(v)])for i,v in enumerate(S,1)if idx(v)in sites]
    check(len(shared)==len({idx(v)for i,v,c in shared}))
    due=[(i,v,c)for i,v,c in shared if c in (0,4)]
    return len(S),len(shared),due[0]if due else (0,None,None)
def main():
    selected=defaultdict(list);samples=[]
    for r in parse(out/'survival60.csv'):selected[int(r['home'])].append(r)
    boards={}
    for t,k,d in iter_unpack('<QQ20064s',decompress(STORE.read_bytes())):
        if t in selected:boards[t]=d
    for u,v,k,m,d in iter_unpack('<QQQI20064s',decompress((P/'witness/five60.gz').read_bytes())):
        if u in selected:boards[u]=d
    check(boards.keys()==selected.keys())
    import ast
    for u,rows in sorted(selected.items()):
        b=bytearray(boards[u]);p=H;t=u
        for r in rows:
            when=int(r['opening'])
            while t<=when:p=step(b,p,True);t+=1
            check(t==when+1)
            n,s,(i,q,c)=witness(b,p,ast.literal_eval(r['z']))
            check(n==int(r['remaining'])and s==int(r['shared']))
            ok=int(i==int(r['delay'])and (str(q)if q else '')==r['cut'])
            samples.append(dict(block=int(r['block']),opening=when,who=r['who'],shared=s,delay=i,pose=q or '',digit=c if i else '',ok=ok,state=r['state']))
    save('static',list(samples[0]),samples)
    print('Initial digits at shared sites',Counter(('test'if r['block']>50 else 'early',int(r['who']=='band'),r['ok'])for r in samples))
    print('Shared and lost',Counter((int(r['shared']>0),r['state']) for r in samples if r['who']=='band'))
if __name__=='__main__':main()
