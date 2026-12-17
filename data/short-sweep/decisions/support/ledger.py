"""Verify against the 683 archived split parameters and direct replay certificates.
Run from this directory. Supply paths to entrances.csv and optional literal .proof files.
"""
import sys,csv
from collections import defaultdict
from pathlib import Path
from formula import *
def direct(n,m,abc):
    tot=domain(m,n)
    assert all(0<=v<=z for v,z in zip(abc,tot))
    dual=[z-v for v,z in zip(abc,tot)]
    g=gaps(n,m,*abc)+gaps(n,m,*dual)
    s=''.join('R'+'L'*l for l in g)
    p=len(s)
    x=y=h=0
    trace=[]
    for side in s:
        trace.append((x,y))
        h=(h+(1 if side=='R' else -1))%4
        x+=(0,1,0,-1)[h]
        y+=(1,0,-1,0)[h]
    assert h==0 and x==-y and abs(x)==2
    # Unfold enough chronological copies to forget any missing past.
    # Explicit physical lattice sites only, no use of affine group order.
    width=max(z[0] for z in trace)-min(z[0] for z in trace)
    depth=width//2+1
    last={}
    board=defaultdict(int)
    ages=[];reads=[]
    for b in range(depth+1):
        for i,(u,v) in enumerate(trace):
            pt=(u+b*x,v+b*y)
            c=board[pt]
            if b==depth:
                assert (n-2==c)==(s[i]=='R'),(n,i,c)
                reads.append(c)
                if c:ages.append(b*p+i-last[pt])
            last[pt]=b*p+i
            board[pt]=(c+1)%n
    val=max(ages)
    assert val==D(m,n,*abc),(n,m,abc,val)
    return s,reads,val
def fastcheck(n,m,abc):
    s,reads,d=direct(n,m,abc)
    limits,terms=compiled[m]
    arg=(n,*abc)
    def active(t):
        return t[3].at(arg)>0 and t[4].at(arg)>0 and t[5].at(arg)==0
    dist=max(z[-1].at(arg) for z in terms if active(z) and z[-2].at(arg)%n)
    assert d==dist
    return d
if __name__=='__main__':
    compiled={m:template(m) for m in modes}
    for m in modes:
        cnt=0
        for n in range(7,11):
            values=[fastcheck(n,m,a) for a in itertools.product(*(range(v+1) for v in domain(m,n)))]
            cnt+=len(values)
            lo,hi,_=modes[m]
            assert (min(values),max(values))==(lo.at((n,0,0,0)),hi.at((n,0,0,0)))
        print('exhaustive',m,cnt,flush=True)
    proofs=Path(sys.argv[2]) if len(sys.argv)>2 else None
    with open('ledger.csv','w') as o:
        w=csv.writer(o,lineterminator='\n')
        w.writerow(['n','half_rights','a','b','c','two_blocks','D','path','pose','read','discovery_flag'])
        count=verified=0
        for r in csv.DictReader(open(sys.argv[1])):
            n=int(r['n']);m=int(r['rights_per_block'])
            abc=tuple(int(r[k]) for k in 'abc')
            assert all(z==u+int(r[key]) for z,u,key in zip(domain(m,n),abc,'ABC'))
            s,read,d=direct(n,m,abc)
            assert len(s)==int(r['period'])
            extra=[]
            if proofs and (proofs/f'{n}.proof').exists():
                a,b,t,rd,flags=(proofs/f'{n}.proof').read_text().splitlines()
                assert t==s and list(map(int,rd.split()))==read
                extra=b.split()[:4]
                verified+=1
            w.writerow([n,m,*abc,len(s),d,*(extra or ['']*4)])
            count+=1
    print('ledger',count,'direct blank tapes also checked',verified)
    assert count==683
    for n in [690,691,1000,2500]:
        assert direct(n,21,(2,0,n-6))[-1]==36*n-68
    print('tail examples verified')
