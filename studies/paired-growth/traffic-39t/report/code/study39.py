"""Tie the turn, inverse, absolute-prefix and held-out controls together."""
from windows39 import *
import early39
from collections import Counter
def subset(cases,name):
    if not cases:return []
    order=[];keys=[];out=[];last=None
    for j,(t,x,y,h,c,n,u,s)in enumerate(indexed()):
        v=s&cases
        if not v or v in keys:continue
        order.append(j);keys.append(v)
        a,b=minimum(keys,cases)
        if not a or len(a)==last:continue
        need(len(a)==len(b)and all(len(set(b)&q)<=1 for q in keys))
        need(set().union(*(keys[i]for i in a))==cases)
        out.append(dict(population=name,size=len(cases),from_clock=t,minimum=len(a),
             chosen=' '.join(str(order[i])for i in a),witnesses=' '.join(map(str,b))))
        last=len(a)
        if last==1:break
    return out
def main():
    first,keys,eliminated=early39.main()
    need(keys==[(-42,-2,1),(-37,0,2),(47,-12,2)])
    patterns=Counter()
    for d in ED.values():
        f=edit(A,d);triple=[]
        for x,y,k in keys:
            j=ix(x,y)
            need(f[j]==(9 if k==1 else 10))
            west=sum(f[m]*(-1)**(j-m-1) for m in range(j-1,j-j%132-1,-1))
            south=sum(f[m]*(-1)**((j-m)//132-1) for m in range(j-132,-1,-132))
            if x==-42:need(south==1)
            elif x==-37:need(west==4)
            else:need(south==4)
            triple.append(south if x==-37 else west)
        patterns[tuple(triple)]+=1
    need(patterns=={(6,4,6):82,(6,6,6):15,(6,2,6):3,(4,4,8):2,(4,2,6):1})
    dump(B,'capacity39',[dict(west1=a,south2=b,west3=c,edits=n)for (a,b,c),n in sorted(patterns.items())])
    r,=read(B/'threshold39.csv')
    need(tuple(int(r[k])for k in ('first','x','y','h','c','slot'))==first)
    limits=[]
    for num,((x,y,k),members)in enumerate(zip(keys,eliminated)):
        h=(x+y)%2+2*(k//2);turn='LR'[k%2]
        limits.append(dict(x=x,y=y,h='NESW'[h],turn=turn,lower_bound=[1,2,1][num],
                   excluded=len(members),edits=' '.join(map(str,sorted(members)))))
    dump(B,'prefix39',limits)
    direct={int(r['index']):r for r in read(B/'inverse39.csv')}
    large={int(r['index']):r for r in read(B/'shell27.csv')[1:]}
    small={int(r['index']):r for r in read(B/'shell18.csv')[1:]}
    need(set(direct)==set(large)==ALL and set(small)=={i for i,r in large.items()if r['test']=='unaligned'})
    z=[];openSet=set();cross=0
    for i in sorted(ALL):
        d=direct[i];e=small.get(i,large[i])
        if d['test']!='open':
            need(all(d[k]==e[k]for k in ('test','clock','x','y','h','colour','balance')))
            cross+=1
        else:need(int(d['clock'])>=int(e['clock']))
        if e['test']in ('unaligned','open'):openSet.add(i)
        z.append(dict(index=i,direct=d['test'],large=large[i]['test'],small=small[i]['test']if i in small else '',
                    inverse=e['test'],clock=e['clock'],reference=e['reference'],
                    probes=' '.join(str(k+1)for k,s in enumerate(eliminated)if i in s)))
    need(all(r['probes']for r in z) and cross>0)
    dump(B,'compare39',z)
    earlier=subset(ALL,'original')+subset(frozenset(small),'after27')+subset(frozenset(openSet),'after18')
    dump(B,'reduced39',earlier)
    print('Direct contradictions',cross,'matched. Inverse',Counter(r['inverse']for r in z))
    w=read(B/'checks.csv');s=read(B/'guard-score.csv');t=read(B/'timing39.csv')
    y=read(B/'readtiming39.csv');e=read(B/'exchanges39.csv')
    c=read(B/'current-blocks33.csv')
    need(len(s)==198 and len(w)==101 and len(c)==len(e)==100)
    need(all(int(r['trip_count'])==int(q['trips'])for r,q in zip(c,e)))
    need(all(r['arc_steps']=='570' and r['arc_same']=='1'for r in w))
    need(all(r[k+'_departures']=='0'for r in w for k in ['reverse','perimeter']))
    gate=[r for r in read(P/'raw/walk.focus') if r['tag']=='gate' and int(r['departure'])]
    need(len(gate)==int(w[-1]['gates_departures'])==4)
    need(all(r['exit']=='0'and r['h']==r['gate_h']for r in gate))
    need([int(r['read'])for r in gate]==[6,8,8,6])
    dump(B,'gate39',gate)
    for transcript in [t,y]:
        need(sum(r['kind']=='block' for r in transcript)==100)
    print('Trips',sum(int(q['trips'])for q in e),'ports seen',sum(int(r['seen'])>0 for r in s))
    print('First switches',sum(int(r['first'])for r in s))
if __name__=='__main__':main()
