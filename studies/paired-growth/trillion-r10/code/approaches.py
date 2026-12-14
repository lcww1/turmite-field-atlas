"""Recover the actual approach to each odd landing from its reversible local dynamics."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from audit import *
def recover(pre,f,end,g,limit=32):
    z=inverse_tail(pre,f,end,g,limit)
    x,y,h=pose(end);counter={p:k for p,(k,t) in g.items()};trace=[]
    for j in range(1,z['steps']+1):
        dx,dy=directions[h];x-=dx;y-=dy
        counter[x,y]-=1
        symbol=counter[x,y]%10
        letter=word[symbol]
        h=(h+(-1 if letter=='R' else 1))%4
        trace.append(dict(side=end['side'],t=end['t']-j,offset=-j,x=x,y=y,heading=h,read=symbol,turn=letter))
    check((x,y,h)==(z['start_x'],z['start_y'],z['start_heading']),'inverse')
    trace.reverse()
    seen={p for p,k in counter.items() if k>0}|{(x,y)}
    bounds=extents(seen)
    for r in trace:
        check(pose(r)==(x,y,h) and counter[x,y]%10==r['read'] and longest(bounds)==pre['side'],'approach')
        counter[x,y]+=1
        h=turn(h,word[r['read']])
        x,y=go(x,y,h)
        bounds=expand(bounds,(x,y))
    check((x,y,h)==pose(end) and bounds==rect(end) and counter=={p:k for p,(k,t) in g.items()},'arrival replay')
    return trace
def approaches(es,fields,cross,out):
    data=[]
    for c in cross:
        s=c['side']
        approach=recover(es[s-1],fields[s-1],es[s],fields[s])
        if c['verdict']=='PASS':
            n=s//2
            check(pose(approach[-2])==(21-n,n-1,0) and approach[-2]['read']==1 and
                  pose(approach[-1])==(20-n,n-1,3) and approach[-1]['read']==0,'approach to expected crossing')
        data.extend(approach)
    output(out/'approaches.csv',data,'side t offset x y heading read turn'.split())
