"""Check the old-colour cause of the first broken turn and replay the local replacement.
The small and large paths are in the same half-turned frame, with no fitted alignment.
"""
from segments import *
from scan import rhs,pose,translation
from collections import Counter
from hashlib import sha256
if not __debug__:raise RuntimeError("assertions required")
base=Path(sys.argv[1]); g=json.loads((base/'columns/output/gates.json').read_text())
R=get('selected.json')
def load(x):
    buf=gzip.decompress(Path(f'replay/streams/{x}.bin.gz').read_bytes())
    r=R[x]
    if x-1 in R:assert len(buf)==r['t']-R[x-1]['t']
    assert buf.count(0)==r['virgin'] and sum(buf.count(c) for c in rhs)==r['rights']
    return split(r,buf)
def right(s):return sum(s.count(i) for i in rhs)
def reconstruct(x,y,B):
    L,A,M,V,N=load(x)
    D=y-x; q=D//2; assert D%6==0
    gate=g[(x-140)%6]; cut=len(bytes.fromhex(gate['begin']))
    pieces=(L[:cut]+bytes.fromhex(gate['climb'])*q+L[cut:], B,
            M[:4]*q+M+M[-4:]*q,V,N[:4]*q+N)
    assert pieces==load(y)
    whole=b''.join(pieces)
    print('complete reconstruction',x,y,len(whole),right(whole),sha256(whole).hexdigest())
    return pieces
# Earlier scale, including the 60-step loop and its later disappearance.
lo=load(42377)[1]
u=316437
assert (lo[302933],lo[u],lo[u+60])==(5,6,7)
loop=lo[u:u+60]
assert pose(loop,(0,0,1))==(0,0,3) and right(loop)==19
q=bytearray(lo[:u]+lo[u+60:]);q[302933]=4;q[u]=5
short=reconstruct(42377,66953,q[:316122]+bytes([5,7,7,5])*12288+q[316122:])[1]
reconstruct(66953,116105,short[:316122]+bytes([5,7,7,5])*24576+short[316122:])
# Crossing preceding the large defect.
D=49152
a=load(86455)[1]
assert a[554329]==4 and a[588629]==5
tmp=bytearray(a)
tmp[588629]=4
b=reconstruct(86455,135607,tmp[:571388]+bytes([4,6,6,4])*(D//2)+tmp[571388:])[1]
assert a.translate(translation)==(b[:571388]+b[571388+2*D:]).translate(translation)
# Check all visits at the affected sites across BOTH full crossings.
def visits(x,sites):
    out={site:[] for site in sites}
    for col in (x,x+1):
        W=load(col);buf=b''.join(W)
        h=1;u=col;v=41-col
        first=R[col]['t']-len(buf)
        reach=0
        for j,z in enumerate(buf):
            if (u,v) in out:
                out[u,v].append((col,j-len(W[0]),z,h,first+j))
            h=(h+(1 if z in rhs else -1))%4
            u+=(0,1,0,-1)[h];v+=(1,0,-1,0)[h]
            reach=max(reach,col-u)
        assert (u,v,h)==(col+1,40-col,1)
        assert reach==R[col]['reach']
    for site,events in out.items():print('all departures',site,events)
    return {k:[q[:4] for q in l] for k,l in out.items()}
s=(66804,11939);upper=(115956,61091);lower=(115956,11939)
assert visits(86455,[s])[s]==[(86455,554329,4,3),(86455,588629,5,1),(86456,593339,6,3)]
v=visits(135607,[upper,lower])
assert v[upper][:2]==[(135607,554329,4,3),(135608,593339,5,3)]
assert v[lower][0]==(135607,686933,4,1) and v[lower][1][1]>=593339
# The entire first excursion differs only by replacing one step.
i=593339
A=load(86456)[1];B=load(135608)[1]
assert A[:i]==B[:i] and (A[i],B[i])==(6,5)
assert len(A)-i-1==85532 and A[i+1:]==B[-85532:]
assert pose(A[:i])==(-19652,-74517,3)
sub=B[i:-85532]
# Make an ordered certificate of the initial colours encountered by the
# segment. Subsequent visits must read exactly what the scanner wrote.
def replay(seq,paint=None):
    x=y=0;h=3;board={};initial=bytearray();west=0
    for j,old in enumerate(seq):
        if (x,y) not in board:
            val=old if paint is None else paint[len(initial)]
            initial.append(val)
        else:val=board[x,y]
        assert 0<val<=19 and val==old
        board[x,y]=1+val%19
        h=(h+(1 if val in rhs else -1))%4
        x+=(0,1,0,-1)[h];y+=(1,0,-1,0)[h]
        west=max(west,-x)
    return bytes(initial),(x,y,h),west
initial,end,west=replay(sub)
assert (len(initial),len(sub),end,west,right(sub))==(125924,132493,(0,-49153,2),2814,65930)
dest=Path('patch-initial.bin.gz')
dest.write_bytes(gzip.compress(initial,mtime=0))
assert replay(sub,gzip.decompress(dest.read_bytes()))==(initial,end,west)
print('patch',len(sub),'first contacts',len(initial),'exit',end,'max west',west,'rights',right(sub))
print('incoming field digest',sha256(initial).hexdigest(),'read stream digest',sha256(sub).hexdigest())
assert len(sub)-1-2*D==34188 and right(sub)-D==16778
assert R[135608]['reach']==R[86456]['reach']+west==22466
new=reconstruct(86456,135608,A[:i]+sub+A[i+1:])
assert R[135608]['rights']-R[86456]['rights']==6*D+16778
assert sum(map(len,new))-sum(map(len,load(86456)))==16*D+34188
# A collapsed strip does not produce a shorter physical loop.
cut=621538-i
assert sub[cut:cut+2*D]==bytes([5,7,7,5])*(D//2)
collapsed=sub[:cut]+sub[cut+2*D:]
tape={};bad=[];x=y=0;h=3
for j,c in enumerate(collapsed):
    if (x,y) in tape and c!=tape[x,y]:bad.append((j,x,y,tape[x,y],c))
    tape[x,y]=1+c%19
    x,y,h=pose([c],(x,y,h))
print('inconsistent visits after deleting the descent',bad)
assert len(bad)==3
