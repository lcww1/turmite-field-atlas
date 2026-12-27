"""Project observed turns on to the earlier membership histories.
Reconcile the fine-grained calls with physical departures and the 101 fields."""
from pathlib import Path
from itertools import groupby
from collections import defaultdict
import sys,json,csv
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'examples'))
import history37 as q
from observe import read,records,board,need,R
from check46 import data,iso
from read46 import seed,BEGIN,END,BLOCK,SITES,targets,groups,project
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
    c=data('reads46.jsonl');s=data('read-samples.jsonl')
    primary={x['call']['checkpoint']:x['call']for x in data('advance46.jsonl') if x['call']['type']=='block'}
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
    import windows39 as w
    pref,f=fields(live);end=f[-1]['t'];start=board(f[0],True)
    watched=targets(seed());need(len(watched)==884 and
        watched=={tuple(map(int,r.split()[:2]))for r in open('report/input/links.txt') if int(r.split()[2])&67108864} and w.SITES<=watched)
    reg=[];filtered=[];remaining=set(w.ALL);first={};sites=set();rows=[]
    # Translate each fixed count difference to a fresh, local 45T control.
    # Until the first changed turn the edited and observed paths coincide.
    for a in rawEvents(live,end):
        if (int(a[1]),int(a[2])) not in watched:continue
        t,x,y,h,c,last,u=map(int,a)
        if not BEGIN<=t<end:continue
        reg.append((u,t,x,y,h,c,1,1));filtered.append((u,t,x,y,h,c,last))
        if (x,y) in w.SITES:
            sites.add((x,y))
            for i in sorted(remaining&w.hits(x,y,c)):
                m=w.ED[i][x,max(y,-1-y)]
                first[i]=dict(index=i,t=t,x=x,y=y,h=h,c=c,edit=(c+m)%10,
                              actual=R[c],control=R[(c+m)%10],position=t+1)
                remaining.remove(i)
    if not live:
        links=[tuple(int(r[k])for k in ('home','t','x','y','h','read','previous'))for r in read(pref+'.links')
                 if (int(r['x']),int(r['y']))in watched]
        need(links==filtered)
    timing=calls(live,end,reg)
    v=start.copy();cursor=0
    for r in f:
        field=board(r,True);t=r['t']
        while cursor<len(filtered) and filtered[cursor][1]<t:
            _,clock,x,y,h,c,stamp=filtered[cursor];cursor+=1
            cnt,prev=v[x,y];need(cnt%10==c and prev-1==stamp)
            v[x,y]=(cnt+1,clock+1)
        need(all(v[z]==field[z]for z in watched))
        rows.append(dict(checkpoint=t,reads=cursor,distinguished=sum(k['t']<t for k in first.values()),
            sites=sum(v[z]!=start[z] for z in w.SITES)))
    need(cursor==len(filtered))
    for i,d in w.ED.items():
        predicted=any((start[x,y][0]+m)%10 not in q.options(start[x,y][0]%10,v[x,y][0]-start[x,y][0])
                          for (x,z),m in d.items()for y in (z,-1-z))
        need(predicted==(i in first))
    print(rows[-1],'unseparated',len(remaining),'distinct times',len({z['t']for z in first.values()}))
    if not live:
        dump(P/'data','readtiming46',timing)
        dump(P/'data','projection46',rows)
        dump(P/'data','different46',[first[k]for k in sorted(first)])
        dump(P/'data','unseen46',[dict(index=i)for i in sorted(remaining)])
if __name__=='__main__':analyse('--live'in sys.argv)
