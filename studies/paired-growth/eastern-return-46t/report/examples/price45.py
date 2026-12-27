"""Replay natural openings and price access to the *original* poses on two boards.
Requires only Python 3.10+ and span44.py. No stored paths or distance tables.
"""
from span44 import *
from collections import defaultdict,deque
import csv
def search(d,targets,prices,ban=None):
    # Monotone integer buckets, keeping the two incoming headings distinct.
    todo=defaultdict(deque);todo[0].append(H)
    cost={H:0};n=0;remaining=1
    while remaining:
        while not todo[n]:n+=1
        v=todo[n].popleft();remaining-=1
        if cost[v]!=n:continue
        if v in targets:return n
        x,y,h=v;c=d[idx(v)]
        s=-1 if 1<=c<=4 else 1
        for k in (0,1):
            if k and v==ban:continue
            a=(h+(-s if k else s))%4
            u=x+D[a][0],y+D[a][1],a
            if not (-55<=u[0]<=76 and -76<=u[1]<=75):continue
            value=n
            if k:
                value+=1
                if prices:
                    digit=(c+1)%10
                    while (1<=digit<=4)==(s==-1):
                        value+=1;digit=(digit+1)%10
            if value<cost.get(u,10**9):
                todo[value].append(u);remaining+=1;cost[u]=value
    raise ValueError('no route')
def tolls(actual,old,cut):
    gate=opposite(cut)
    check(step(actual,cut) in ring(actual,old[0]))
    approach=search(actual,{gate},True)
    avoid=search(actual,set(old),True,gate)
    c=actual[idx(cut)]
    price=next(j for j in range(1,11)if (1<=c<=4)!=(1<=(c+j)%10<=4))
    return dict(gate=gate,at_cut=c,approach=approach,price=price,via=approach+price,bypass=avoid)
def run(home,opening,start):
    a=bytearray(start);p=H
    for t in range(home,opening):
        p=step(a,p,True);check(p!=H)
    # Predict from the pre-opening board alone.
    L=ring(a);i=L.index(p);y,z=L[i+1:i+3];q=opposite(p);b=opposite(z)
    old=ring(a,q)
    check(eligible(p) and H not in old and a[idx(p)] in (0,4))
    check(b in L[:i] and a[idx(z)] in (0,4))
    J=ring(a,opposite(y))if a[idx(y)] in (0,4) else []
    check(not (set(L+old)&set(J)))
    distance=i-L.index(b)
    expected=[q,y]+J[1:]+J[:1]+[z]+L[L.index(b)+1:i+1]+old[1:]
    # Replay the actual writes from P through the next home.
    f=a.copy();v=p
    for k,w in enumerate((p,y,z)):
        check(v==w);v=step(f,v,True)
        reach=set(ring(f))
        check(set(old)<=reach if k<2 else not set(old)&reach)
    new=ring(f,q)
    check(new==expected and len(new)==len(old)+distance+2+len(J))
    end=opening+3
    while v!=H:
        v=step(f,v,True);end+=1
        check(end-home<=40128)
    g=f.copy()
    for w in (p,z):g[idx(w)]=a[idx(w)]
    check(ring(f,q)==new and ring(g,q)==old)
    data=dict(home=home,opening=opening,pose=p,cut=z,close=end,original=len(old),
        distance=distance,extra=len(J),closing=len(new))
    for name,prices in [('turns',False),('visits',True)]:
        for tag,board in [('control',g),('actual',f)]:
            data[name+'_'+tag]=search(board,set(old),prices)
    data.update(tolls(f,old,z))
    check(data['visits_actual']==min(data['via'],data['bypass']))
    check(data['turns_actual']<=data['turns_control'])
    return data
def main():
    p=Path(__file__)
    states=iter_unpack('<QQ20064s',decompress(p.with_suffix('.gz').read_bytes()))
    with p.with_suffix('.csv').open() as inp:
        for case,row in zip(states,csv.DictReader(inp),strict=True):
            result=run(*case)
            check({k:str(x)for k,x in result.items()}==row)
            print(row['opening'],row['pose'],'size',row['original'],'->',row['closing'],
                'turns',row['turns_control'],'->',row['turns_actual'],
                'visit cost',row['visits_control'],'->',row['visits_actual'],
                '= min('+row['approach']+' + '+row['price']+', '+row['bypass']+')')
    print('Writing walk, order, two restored sites and all route costs agree.')
if __name__=='__main__':main()
