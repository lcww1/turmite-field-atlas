"""First possible loss of the final gate circuit, using the existing
upper-half distance and compulsory-short-trip bounds."""
from junction import predict,steps,pairs,colour,opposite
from turn37 import before,q,f,cycle,read,board,records,need,B,R,dump,END
from ast import literal_eval
from collections import Counter
import sys
def main():
    change=36602602409060
    d=before(False)[change];trip,e=f.literal(d)
    u=change+len(trip)
    north=(45,1,0);south=(45,1,2)
    need(len(cycle(d,north))==28 and len(cycle(d,south))==4)
    need([trip[i]for i in (136,139)]==[(46,2,2,4),(46,1,3,4)])
    r=list(records("report/raw/walk"))[-1];v=board(r)
    need(r['t']==END and (r['x'],r['y'],r['h'])==q.H)
    tip=bytearray(v[x,y]%10 for y in range(-76,76)for x in range(-55,77))
    ring=cycle(e,north);occ=Counter(z[:2]for z in ring)
    need(len(ring)==44 and q.H not in ring and ring==cycle(tip,north))
    need(all(p in ring for p in (north,south,(45,-2,3),(45,-2,1))))
    # Compare every later write at each site to eliminate a hidden
    # loss and restoration between checkpoints.
    counts=Counter()
    with open("report/raw/walk.outer")as stream:
        next(stream)
        for row in stream:
            t,x,y,h,c,*rest=row.split(',')
            if int(t)<u:continue
            s=int(x),int(y)
            if s in occ:
                counts[s]+=1
                need((s[0],s[1],int(h))not in ring and int(c)not in (0,4))
    need(all((e[q.ix(*s)]+counts[s])%10==tip[q.ix(*s)]for s in occ))
    need(all(occ[x,y]==occ[x,-1-y]for x,y in occ))
    ports=[opposite(p) for p in ring if occ[p[:2]]==1]
    _,dist=predict.levels(tip)
    dyn=list(steps(pairs.pair(tip),500))
    price=[]
    upper=[z for z in ports if z[1]>=0]
    need(len(upper)==16 and len(ports)==32)
    old={literal_eval(v['pose']):int(v['dynamic'])for v in read(B/'next-bounds.csv')}
    for z in upper:
        k=q.cells(z);c=tip[k];cost=predict.price(c)
        phase=(END+4*int(colour(opposite(z),tip)==colour(q.H,tip)))%8
        limit=dist[z]+cost-1
        earliest=1+next(j for j,n in enumerate(dyn) if n>=limit and (END+4*j)%8==phase)
        # The older bounds additionally assume no other protected circuit
        # has changed. They need not be tight for this single ring.
        need(phase==4*(1-colour(opposite(z),tip)))
        price.append(dict(pose=z,digit=c,visits=cost,read=(c+cost-1)%10,phase=phase,
            approach=dist[z],active=limit,trip=earliest,shared=int(z in old),joint_min_prior=old.get(z,'')))
    price.sort(key=lambda v:(v['trip'],v['pose']))
    dump(B,'gate44',price)
    dump(B,'ring44',[dict(index=i,x=x,y=y,h=h,digit=tip[q.ix(x,y)],writes=counts[x,y],multiplicity=occ[x,y])
               for i,(x,y,h)in enumerate(ring)])
    print(u,len(occ),'sites',sum(counts.values()),'later visits',len(set(upper)&set(old)),'overlap')
    print([(r['pose'],r['visits'],r['trip']) for r in price[:6]])
if __name__=='__main__':main()
