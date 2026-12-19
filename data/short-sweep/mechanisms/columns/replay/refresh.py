"""Check the two colours supplied by the exterior. Inputs are the published six templates."""
from pathlib import Path
import sys, json
if not __debug__: raise RuntimeError('Enable assertions')
spec=json.loads((Path(sys.argv[1])/'columns/output/gates.json').read_text())
word='LLRLRRLLLRLLLLLLLLL'
def labels(x):
    return [bytes.fromhex(spec[(x-140)%6][kind]) for kind in ('begin','climb','top','bottom')]

def path(p,reads):
    u,v,h=p
    steps=[]
    for c in reads:
        steps.append((u,v,c))
        h=(h+(1 if word[c%19]=='R' else -1))%4
        u+=(0,1,0,-1)[h]
        v+=(1,0,-1,0)[h]
    return (u,v,h),steps

def advance(p,reads):
    end,steps=path(p,reads)
    for u,v,c in steps:
        assert board.get((u,v),0)==c
        board[u,v]=1+c%19
    return end

# Only the current and previous four leads can contribute once x−4 ≥ 140.
# At these two latitudes, begin, top and bottom are all excluded for j ≥ 300.
# The 16-step loop covers the same queried row when both j and x decrease by 12
# and the loop index decreases by three. Its phase and direction are unchanged.
for j in range(300,306):
    a,b,c,d=labels(j)
    pre,beg=path((0,41,1),a)
    after,climb=path(pre,b)
    assert pre==(-1,190+2*(j%2),3)
    assert len(b)==16 and after==(pre[0],pre[1]+4,pre[2])
    high,top=path((-1,-90,3),c)
    assert high==(-6,-92,2)
    end,base=path((-10,16,2),d)
    assert end==(1,40,1)
    assert max(u for u,v,s in beg+climb+top+base)<=0
    assert max(v for u,v,s in beg+base)<=196
    assert min(v for u,v,s in top)>=-92
    assert all(189<=v<=196 for u,v,s in climb)
# For x≥316 all possible j≥312. The old, shifted column j' is ≥300.
assert 196-300 < -3 and 300-92 > -2
assert 196-312+4*2 < -3
# The last three loops at j' start at index ≥ (j'−141)/2−3.
assert 189+300-282-12 > -2
# Literal blank prefix.
u=v=0
h=2
board={}
for t in range(1789227):
    assert u<140
    c=board.get((u,v),0)
    board[u,v]=1+c%19
    h=(h+(1 if word[c%19]=='R' else -1))%4
    u+=(0,1,0,-1)[h]
    v+=(1,0,-1,0)[h]
assert (u,v,h)==(140,-99,1) and len(board)==33837
# Replay the exterior, jumping directly between the two designated gates.
for x in range(140,316):
    a,b,c,d=labels(x)
    high=advance((x,41-x,1),a+b*((x-140)//2)+c)
    assert high==(x-6,x-92,2)
    if x==140:
        initial=[board[x+j,y] for y in (-2,-3) for j in range(-7,-3)]
        assert initial==[11,6,5,4,10,8,5,4]
        print('Initial upper gate, column 140',initial)
    assert [board[x-4,y] for y in (-2,-3)]==[4,4]
    assert advance((x-10,16-x,2),d)==(x+1,40-x,1)
print('Reference pair at columns 140 through 315', [4,4])
print('Six template extents and twelve-column contraction inequalities verified.')
