"""Paired upper excursions. Offsets are before turning and zero based."""
from scan import *
import hashlib,numpy as np
R=get('selected.json')
raw=Path(sys.argv[1])
g=json.loads((Path(sys.argv[2])/'columns/output/gates.json').read_text())
def data(x):
    s=(raw/f'{x}.bin').read_bytes()
    r=R[x]
    if x-1 in R:assert len(s)==r['t']-R[x-1]['t']
    assert sum(s.count(a) for a in rhs)==r['rights'] and s.count(0)==r['virgin']
    return s
def prefix(u,v):
    i=0
    while i+4096<=min(len(u),len(v)) and u[i:i+4096]==v[i:i+4096]:i+=4096
    while i<min(len(u),len(v)) and u[i]==v[i]:i+=1
    return i
def trajectory(s,x):
    turns=np.frombuffer(s.translate(translation),np.uint8).astype(np.int32)*2-1
    h=(np.cumsum(turns,dtype=np.int32)+1)&3
    xx=x+np.cumsum(np.array([0,1,0,-1],np.int32)[h],dtype=np.int32)
    yy=41-x+np.cumsum(np.array([1,0,-1,0],np.int32)[h],dtype=np.int32)
    assert (xx[-1],yy[-1],h[-1])==(x+1,40-x,1)
    return (np.r_[np.int32(x),xx[:-1]],np.r_[np.int32(41-x),yy[:-1]],np.r_[np.int32(1),h[:-1]])
def writer(x,inds):
    s=data(x)
    a,b,h=trajectory(s,x)
    n=len(split(R[x],s)[0])
    print('reach first',x,int(x-a.min()),int(a.argmin()-n))
    sites=[]
    for i in inds:
        j=n+i
        if not 0<=j<len(s): continue
        site=(int(a[j]),int(b[j]))
        sites.append(site)
        print('At',x,'upper offset',i,'absolute t',R[x]['t']-len(s)+j,'site',site,'relative',(site[0]-x,site[1]-x),'dir',int(h[j]),'colour',s[j])
    for k in range(x,max(x-3,0),-1):
        if k not in R or not (raw/f'{k}.bin').exists():break
        if k!=x:
            s=data(k)
            a,b,h=trajectory(s,k)
            n=len(split(R[k],s)[0])
        for site in sorted(set(sites)):
            ids=np.where((a==site[0])&(b==site[1]))[0]
            if ids.size:
                print('site',site,'in',k,'count',ids.size,'upper offset,colour,heading',[(int(j)-n,s[j],int(h[j])) for j in ids[:24]])
def pieces(x):
    return split(R[x],data(x))
def inspect(x,y):
    print('PAIR',x,y)
    L,A,M,V,N=pieces(x)
    l,B,m,v,n=pieces(y)
    D=y-x
    q=D//2
    gate=g[(x-140)%6]
    cut=len(bytes.fromhex(gate['begin']))
    print('Outer',L[:cut]+bytes.fromhex(gate['climb'])*q+L[cut:]==l,M[:4]*q+M+M[-4:]*q==m,V==v,N[:4]*q+N==n)
    print('A,B',len(A),len(B),'largest B runs',sorted(runs(B),key=lambda e:e[0]-e[1])[:4])
    print('raw lcp', prefix(A,B),'turn lcp',prefix(A.translate(translation),B.translate(translation)),'suffix',prefix(A[::-1],B[::-1]))
    candidates=[(i,j,a)for i,j,a in runs(B)if j-i>=2*D]
    if not candidates:
        print('no long run')
        return
    scoring=[]
    for i,j,block in candidates:
        edits=B[:i]+B[i+2*D:]
        a=prefix(A,edits)
        z=prefix(A[::-1],edits[::-1])
        c=prefix(A.translate(translation),edits.translate(translation))
        d=prefix(A.translate(translation)[::-1],edits.translate(translation)[::-1])
        scoring.append((c+d,a+z,i,j,block,a,z,c,d))
    _,_,i,j,block,a,z,c,d=max(scoring)
    print('normalization',i,j,block,'old',a,z,'turn',c,d,'length residual',len(B)-len(A)-2*D)
    print('mismatch counts on common turn prefix and suffix')
    edits=B[:i]+B[i+2*D:]
    for n1,n2,k in [(0,0,c),(len(A)-d,len(edits)-d,d)]:
        zz=np.flatnonzero(np.frombuffer(A[n1:n1+k],np.uint8)!=np.frombuffer(edits[n2:n2+k],np.uint8))
        print(len(zz),[(n1+int(t),A[n1+t],edits[n2+t]) for t in zz[:8]])
    for u in set([a,c]):
        if u<min(len(A),len(edits)):
            print('first difference',u,A[u],edits[u],pose(A[:u]),pose(B[:u+(2*D if u>=i else 0)]))
    if len(A)==len(edits) and c==len(A):
        zz=np.flatnonzero(np.frombuffer(A,np.uint8)!=np.frombuffer(edits,np.uint8))
        probes=list(map(int,zz[:3]))
    else:probes=sorted(set([a,c,len(A)-d]))
    writer(x,probes)
    writer(y,[j+(2*D if j>=i else 0)+(len(edits)-len(A) if j==len(A)-d and j>c else 0) for j in probes])
if __name__=='__main__':
    inspect(int(sys.argv[3]),int(sys.argv[4]))
