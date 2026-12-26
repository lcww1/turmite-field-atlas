"""Project observed turns on to the earlier membership histories.
Reconcile the fine-grained calls with physical departures and the 101 fields."""
from pathlib import Path
from itertools import groupby
from collections import defaultdict
import sys,json,csv
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'examples'))
import history37 as q
from observe import read,records,board,need,R
from check38 import data,iso
from read38 import seed,BEGIN,END,BLOCK,SITES,targets,groups,project
from named33 import extract,A,B
from race29 import dump
P=Path('report')
def rawEvents(live,t):
    if live:
        for j in range(BEGIN+BLOCK,t+1,BLOCK):
            path=Path('work/ordinal',str(j),'events')
            with path.open()as f:
                for z in f:yield z.split(',',7)[:7]
    else:
        with (P/'raw/walk.outer').open()as f:
            next(f)
            for z in f:yield z.split(',')
def calls(live,end,actual):
    c=data('reads38.jsonl');s=data('read-samples.jsonl')
    primary={x['call']['checkpoint']:x['call']for x in data('advance38.jsonl') if x['call']['type']=='block'}
    path=Path('work/mirror.log')if live else P/'forecasts/mirror.txt'
    times={int(z.split(',')[1]):z.split()[0]for z in path.read_text().splitlines()if ' C,'in z}
    rows=[];expected=[];cnt=0
    for i,(a,b)in enumerate(zip(c,s)):
        r=a['call'];event=r['type']=='event'
        t=r['events'][0][0] if event else r['checkpoint']
        boundary=BEGIN+((t-BEGIN-1+int(event))//BLOCK+1)*BLOCK
        if boundary>end:need(live);break
        need(b['index']==i and iso(a['at'])<=iso(b['requested'])<=iso(b['received']))
        if event:
            expected.extend((r['home'],*v)for v in r['events']if v[0]<end)
        else:
            cnt+=1
            need(t==BEGIN+BLOCK*cnt and all(primary[t][k]==v for k,v in r.items()))
        rows.append(dict(index=i,kind=r['type'],clock=t,call=a['at'],sample_at=b['received'],
            last_checkpoint=b['checkpoint'],last_link=b['link'],ahead=int(max(b['checkpoint'],b['link'])<t),
            mirror=times[boundary],lead=round((iso(times[boundary])-iso(a['at'])).total_seconds(),3)))
    if not live:need(cnt==100 and len(c)==len(s))
    stop=BEGIN+BLOCK*cnt
    need([x for x in expected if x[1]<stop]==[x for x in actual if x[1]<stop])
    print('Read calls',cnt,'blocks,',len(expected),'departures. Blocks ahead of both later samples',
          sum(x['ahead']for x in rows if x['kind']=='block'))
    return rows
def fields(live):
    pref='work/run/walk'if live else 'report/raw/walk'
    a=[r for r in records(pref)if r['kind']in ('I','C')]
    if live:
        a=[r for r in a if r['kind']=='I'or Path('work/ordinal',str(r['t']),'check').exists()]
    need(all(r['t']==BEGIN+j*BLOCK for j,r in enumerate(a)))
    if not live:need(len(a)==101)
    return pref,a
def analyse(live):
    controls,paths=q.earlier()
    tab=q.table(paths); s34=q.loadInterval(34)
    pref,f=fields(live);end=f[-1]['t'];start=board(f[0],True)
    watched=targets(seed()); need(len(watched)==77)
    reg=[];seen=set(SITES[:2]);first=[];filtered=[];gate=[]
    for a in rawEvents(live,end):
        if (int(a[1]),int(a[2])) not in watched:continue
        t,x,y,h,c,last,u=map(int,a)
        if not BEGIN<=t<end:continue
        p=(x,y,h);z=p[:2];n=project(seen)
        if z in SITES and z not in seen:
            need(c==1 and last<BEGIN and n>1)
            seen.add(z)
            first.append(dict(site=z,read_clock=t,position_clock=t+1,heading=h,read=c,
                 measured=q.step(p,1),alternative=q.step(p,0),before=n,after=project(seen),
                 symmetric_before=2 if n==3 else 1,symmetric_after=1))
        if z in SITES[2:]:gate.append((t,x,y,h,c,u))
        reg.append((u,t,x,y,h,c,n,project(seen)))
        filtered.append((u,t,x,y,h,c,last))
    if not live:
        links=[tuple(int(r[k])for k in ('t','x','y','h','read','home'))for r in read(pref+'.links')
                 if (int(r['x']),int(r['y']))in SITES[2:]]
        need(links==gate)
    timing=calls(live,end,reg)
    v=start.copy();cursor=0;rows=[]
    for r in f:
        field=board(r,True);t=r['t']
        while cursor<len(filtered) and filtered[cursor][1]<t:
            _,clock,x,y,h,c,stamp=filtered[cursor];cursor+=1
            cnt,prev=v[x,y];need(cnt%10==c and prev-1==stamp)
            v[x,y]=(cnt+1,clock+1)
        need(all(v[z]==field[z]for z in watched))
        active={z for z,k,n in zip(SITES,q.keys,q.visits)if field[z][0]-s34[k]>n}
        mask=''.join(str(int(s in active))for s in SITES)
        domain=[q.options(s34[k]%10,field[z][0]-s34[k])for k,z in zip(q.keys,SITES)]
        survivors=[h for h in paths if all(j in vs for j,vs in zip(h,domain))]
        m=len(set(paths[h]for h in survivors))
        need(m==project(active) and len(survivors)==tab[mask]['assignments'])
        sym=[h for h in survivors if h[0]==h[1] and h[2]==h[3]]
        rows.append(dict(checkpoint=t,mask=mask,assignments=len(survivors),histories=m,
              symmetric_assignments=len(sym),symmetric_histories=len(set(paths[h]for h in sym)),
              upper=field[SITES[2]][0],lower=field[SITES[3]][0],reads=cursor))
    need(cursor==len(filtered))
    if end>=37040000000000:
        need([x['read_clock']for x in first]==[37036964576710,37036964576717] and rows[-1]['histories']==1)
    print('Gate positions',first,'final',rows[-1])
    if not live:
        for name,source in [('projection',rows),('first',first),('readtiming',timing)]:
            dump(B,name+'38',source)
if __name__=='__main__':analyse('--live'in sys.argv)
