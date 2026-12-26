"""Check three absolute traffic lower bounds and the decisive short trip.
The measured prefix and its ordering in the blank walk are inputs. No ordinal
turn at either gate is used. Python 3.10+, no external packages.
"""
from history39 import *
from resolve38 import trip
from collections import defaultdict
def entries(g):
    # Compute traffic from the north and east margins. Input B is S on
    # even squares and W on odd ones. Its left turn goes to output O.
    out=[None]*len(g);above=[0]*132;right=0
    for j in range(len(g)-1,-1,-1):
        n=g[j];x=j%132;y=j//132
        odd=(x-55+y-76)%2
        B,P=(right,above[x])if odd else (above[x],n-right)
        nl=(n//10)*4+sum(c<n%10 for c in (1,2,3,4))
        bl=(B+nl-P)//2;need(2*bl==B+nl-P)
        al=nl-bl
        out[j]=(al,n-B-al,bl,B-bl)
        right=n-right;above[x]=n-above[x]
        if x==0:need(right==0)
    need(not any(above))
    return out
def markers():
    groups=[(t,g)for t,*g in struct.iter_unpack('<20065Q',decompress((root/'markers39.gz').read_bytes()))]
    need(len(groups)==4)
    z=[]
    for t,g in groups:
        need(sum(g)==t)
        z.extend((s,x,y,h,c)for s,(x,y,h),c,_ in trip(t,g)[1]
                 if (x,y)in ((47,-12),(-42,-2)))
    need(z==[(7988641,47,-12,1,0),(7989449,47,-12,3,1),
             (460487117516,-42,-2,0,0),(460487119816,-42,-2,2,1)])
    # A short backward trace across the preceding homes recovers the first W-to-S turn.
    t,*g=struct.unpack('<20065Q',decompress((root/'cross39.gz').read_bytes()))
    x=y=h=0;seen=[]
    for s in reversed(range(t-595,t)):
        x-=(h==1)-(h==3);y-=(h==0)-(h==2)
        j=ix(x,y);need(g[j]>0);g[j]-=1
        c=g[j]%10;h=(h+(3 if RIGHT[c]=='R'else 1))%4
        if (x,y)==(-37,0):seen.append((s,h,c))
    need(g[ix(-37,0)]==1 and seen==[(1232797593109,3,2),(1232797593105,1,1)])
    print('Earlier departures at',z[1][0],z[2][0],seen[0][0])


def main():
    markers()
    snaps=[(t,g)for t,*g in struct.iter_unpack('<20065Q',decompress((root/'prefix39.gz').read_bytes()))]
    ((begin,a),(end,b),(final,g))=snaps
    need(all(sum(q)==t for t,q in snaps))
    home,*f=struct.unpack('<20065Q',decompress((root/'cross39.gz').read_bytes()))
    need(begin<=home<end and sum(f)==home)
    edits0=edits();base=loadInterval(34)
    early,prev,close,late=map(entries,(a,f,b,g))
    actual=list(solve(g))
    need(late==[z for p,z,r in actual])
    subs=[1,10,11]
    possibilities=defaultdict(set)
    for i in subs:
        budget=entries(edit(base,edits0[i]))
        for j,(s,v) in enumerate(zip(late,budget)):
            for k in range(4):
                if v[k]<s[k]:possibilities[j,k].add(i)
    need(all(len(v)==1 for v in possibilities.values()))
    need(set.union(*possibilities.values())==set(subs))
    # Generate the decisive trip. Check that the prefix before the trip fits
    # every budget of edit 10, then locate its first actual exhaustion.
    z=entries(edit(base,edits0[10]))
    need(all(v<=w<=limit for p,q,bud in zip(early,prev,z)
             for v,w,limit in zip(p,q,bud)))
    endfield,trace=trip(home,f)
    costs=[list(q)for q in prev];first=None
    for t,(x,y,h),c,_ in trace:
        j=ix(x,y);k=(h&2)+int(RIGHT[c]=='R')
        costs[j][k]+=1
        if first is None and costs[j][k]>z[j][k]:
            first=(t,x,y,h,c,k)
    need(first is not None)
    need(entries(endfield)==list(map(tuple,costs)))
    need(all(v<=w<=limit for p,q,bud in zip(costs,close,late)
             for v,w,limit in zip(p,q,bud)))
    t,x,y,h,c,k=first
    print('Edit 10 first fails at pre-read clock, x, y, heading, digit, slot',first)
    keys=[(-42,-2,1),(x,y,k),(47,-12,2)]
    probes=[(ix(x,y),k)for x,y,k in keys]
    need([late[j][k] for j,k in probes]==[1,2,1])
    need([early[j][k] for j,k in probes]==[1,0,1])
    eliminated=[set() for _ in keys]
    for i,d in edits0.items():
        need(all((x,max(y,-1-y))not in d for x,y,k in keys))
        field=edit(base,d)
        for num,(j,k)in enumerate(probes):
            # Only the row and column of this location are needed.
            east=sum(field[m]*(-1)**(m-j-1) for m in range(j+1,(j//132+1)*132))
            north=sum(field[m]*(-1)**((m-j)//132-1)for m in range(j+132,len(field),132))
            n=field[j];odd=(j%132-55+j//132-76)%2
            B,P=(east,north)if odd else(north,n-east)
            nl=(n//10)*4+sum(r<n%10 for r in (1,2,3,4))
            bl=(B+nl-P)//2;al=nl-bl
            cap=(al,n-B-al,bl,B-bl)[k]
            if cap<late[j][k]:eliminated[num].add(i)
    need(set.union(*eliminated)==set(edits0) and 10 in eliminated[1])
    need(set(edits0)-(eliminated[0]|eliminated[2])=={10})
    print('Witnesses',keys,'cover',list(map(len,eliminated)),'edits, 103 distinct. Three are necessary.')
    return first,keys,eliminated
if __name__=='__main__':main()
