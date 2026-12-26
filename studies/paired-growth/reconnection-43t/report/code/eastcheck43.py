"""Frontier of the eastern loop. Verify each actual move against two captured trips."""
import struct,sys,subprocess,json
from pathlib import Path
from collections import Counter
from observe import board as ledger,records
from walk21 import digitfield
from guards import build
from results43 import read,save
from east43 import *
from east43 import board as board_E
from approach41 import passage
live='--live' in sys.argv
folder=Path("work/run" if live else "report/raw")
def backward(q):
    t=q['t']
    c=ledger(q)
    a=[c[j%132-55,j//132-76] for j in range(20064)]
    msg=struct.pack('<20068Q',t,U,idx((q['x'],q['y'],q['h'])),q['h'],*a)
    data=subprocess.check_output(['work/rewind39'],input=msg)
    j,h,*digits=struct.unpack('<20066Q',data)
    need(t==42390000000000 and j==idx(H) and h==0 and sum(digits)==U)
    need(bytes(z%10 for z in digits)==board_E())
    print('Recovered eastern board by reversing',t-U,'moves.')
def frontier(d):
    g=build(d,band=27,extra=[(-46,7,1),E])
    Q=set(cycle(d,E))
    need(len(Q)==28 and Q<=g['guard']and not g['outside'] and not g['failed'])
    ports=[q for q in g['ports'] if opposite(q) in Q]
    print('Guard',len(g['loops']),len(g['guard']),len(g['ports']),'ports',[(p,d[idx(p)])for p in ports])
    for v in g['ports']:need(d[idx(v)] not in (0,4))
    # Distinct site visits before the first switch at any boundary port.
    return [dict(pose=p,initial=d[idx(p)],reads=' '.join(str((d[idx(p)]+j)%10)for j in range(next(k for k in range(1,11) if (d[idx(p)]+k-1)%10 in (0,4)))))
        for p in ports], g
def opening(d):
    from paths31 import chains
    from plan30 import cost
    ports,g=frontier(d)
    spec={idx(v):(v[2],d[idx(v)],cost[d[idx(v)]])for v in g['ports']}
    test=chains(spec)
    def label(i):return (i%132-55,i//132-76,spec[i][0])
    for rec in ports:
        j=idx(rec['pose'])
        line=[(p,w)for p,w in zip(test['paths'],test['winners'])if j in p]
        if line:
            path,w=line[0]
            rec.update(chain=' '.join(str(label(i))for i in path),leader=label(w),can_be_first=int(j==w))
        else:
            rec.update(chain='closed',leader='',can_be_first=0)
        p=rec['pose']
        if rec['can_be_first']:
            need(p[2]==2 and d[idx(p)]>=5)
            c=d.copy()
            c[idx(p)]=0
            physical=step(c,p,True)
            need(physical==(p[0]-1,p[1],3))
            q=p;trace=[]
            for _ in range(8):
                if q==Z:break
                q=step(c,q)
                trace.append(q)
            need(q==Z and len(trace)==7-2*(p[0]-44) and trace==ROUTE[-len(trace):])
            rec.update(physical_next=physical,frozen_moves=len(trace),suffix=trace)
        else:rec.update(physical_next='',frozen_moves='',suffix='')
    return ports,g

def next_opening(r):
    from discount import improve
    from axis import cuts,R
    t,f=cuts(R,r)
    d=digitfield(f)
    if cycle(d,E)!=cycle(trip(trip(board_E())[1])[1],E):
        print('Eastern circuit changed by',t)
        return
    ports,g=opening(d)
    price={row['pose']:row for row in improve(r,False,27,[(-46,7,1),E])}
    for row in ports:
        v=price[row['pose']]
        row.update(home=t,trips=v['dynamic'],visits=v['visits'],phase=v['phase'])
    print('Eastern loop candidates',[(p['pose'],p['trips'],p['visits'])for p in ports if p['can_be_first']])
    save('eastNext',ports)

def physical():
    data,checks=check()
    need(Path('report/lean/EastData43.lean').read_text()==data)
    r=list(records(folder/'walk'))
    row=next(q for q in r if q["t"]==42390000000000)
    if '--rewind'in sys.argv:backward(row)
    d=board_E()
    start=digitfield(ledger(r[0]))
    first=digitfield(ledger(row))
    expected=[]
    for t,n in [(U,788),(W,636)]:
        P,f,_=trip(d)
        need(len(P)==n)
        for j,p in enumerate(P):
            if max(abs(p[0]),p[1],-p[1]-1)>=27:expected.append((t+j,*p,d[idx(p)],t))
            step(d,p,True)
        need(d==f)
    ports,g=opening(d)
    need([r['pose'] for r in ports if r['can_be_first']]==[(44,4,2),(45,5,2),(46,6,2),(47,7,2)])
    print('Cut',W+636,'ports',len(ports))
    need(cycle(first,E)==cycle(d,E))
    trial=start.copy()
    commands=[]
    for t,y in [(U+365,4),(U+369,2),(W+273,4)]:
        p,trace=passage(trial,y)
        need([a[1:5] for a in expected if t<=a[0]<t+len(trace)]==trace)
        commands.append(dict(t=t,row=y,end=p,reads=''.join(str(a[-1])for a in trace)))
    for y in range(76):
        for x in range(45,49):
            i=idx((x,y,0))
            need(trial[i]==first[i])
    p,trace=passage(trial,4)
    need(p==Z and [a[:3]for a in trace]==ROUTE[:-1] and [a[-1]for a in trace]==[1,8,3,9,1,5])
    print('Three observed entries',commands,'next imposed',trace)
    if live:return
    got=[];touched=[];until=None
    sites={v[:2] for v in cycle(d,E)}
    seen={v[:2]:v for v in g['ports']}
    with (folder/'walk.outer').open()as file:
        next(file)
        for line in file:
            t,x,y,h,c,_,u=map(int,line.split(','))
            if t<U:continue
            if t<W+636:got.append((t,x,y,h,c,u));continue
            if y<0:continue
            if (x,y) in sites:touched.append((t,x,y,h,c))
            if until is None and (x,y) in g['sites']:
                need((x,y) in seen and seen[x,y]==(x,y,h))
                if c in (0,4):until=t
    need(got==expected)
    print('All',len(got),'eastern outer reads matched. Subsequent loop touches',len(touched),touched[:3],'first guard switch',until)
    need(touched[:2]==[(42699116085108,44,4,2,5),(42699116085111,44,3,1,5)])
    save('eastTouches',[dict(clock=t,x=x,y=y,h=h,read=c,changed=int(c in (0,4)))for t,x,y,h,c in touched])
    stamp=read(Path('report/data/readtiming43.csv'))
    for j,line in enumerate(Path('report/forecasts/reads43.jsonl').read_text().splitlines()):
        a=json.loads(line)
        if a['call'].get('type')!='event':continue
        if a['call'].get('home')in (U,W):
            print('Read forecast',a['call']['home'],a['at'],'ahead',stamp[j]['ahead'],'last checkpoint',stamp[j]['last_checkpoint'])
    save('eastRepairs',checks);save('eastEntry',commands);save('eastFrontier',ports)
    next_opening(r[-1])

if __name__=='__main__':physical()
