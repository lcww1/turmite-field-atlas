"""Project observed turns on to the earlier membership histories.
Reconcile the fine-grained calls with physical departures and the 101 fields."""
from pathlib import Path
from itertools import groupby
from collections import defaultdict
import sys,json,csv
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'examples'))
import history37 as q
from observe import read,records,board,need,R
from check37 import data,iso
from read37 import seed,BEGIN,END,BLOCK,SITES,targets,groups,project
from named33 import extract,A,B
from race29 import dump
P=Path('report')
def historical():
    alltrips=extract(A,'prior')[0]
    west=json.loads((P/'examples/west36.json').read_text())
    need((west['home'],bytearray.fromhex(west['digits'])) in [(a,d)for a,b,k,d in alltrips])
    a=json.loads((A/'transfer36.json').read_text())
    need(a['35590000000000']['schedules']==46)
    s=a[str(BEGIN)];gs=s['groups']
    need(s['schedules']==10 and [z['active']for z in gs]==[0,1,1,0])
    need([tuple(z['offsets']) for z in gs[1:3]]==list(q.times))
    need([z['essential']for z in gs[1:3]]==[[list(p)]for p in SITES[:2]])
    need(q.sites==SITES and seed()==bytes(x%10 for x in q.loadInterval(36)))
    return q.earlier()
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
    c=data('reads37.jsonl');s=data('read-samples.jsonl')
    primary={x['call']['checkpoint']:x['call']for x in data('advance37.jsonl') if x['call']['type']=='block'}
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
def changes(d,arc,trip,home,sites):
    # Only sites used on the reference paths enter these flags.
    # The map is partial elsewhere. Never follow a rerouted edge on that map.
    order=list(dict.fromkeys(z[:2]for z in arc))
    need(min(max(abs(x),y,-1-y)for x,y in order)>=27)
    def test():
        switches={z for z in order if R[d[z]]!=R[sites[z]]}
        return (''.join(R[d[z]]for z in q.small),next((i for i,p in enumerate(arc[:416]) if p[:2]in switches),416),len(switches))
    prior=test();out=[];written=[]
    for t,x,y,h,c in trip:
        s=x,y
        need(d[s]==c)
        if c in (0,4):
            written.append((t,x,y,h,c))
        d[s]=(c+1)%10
    post=test()if written else prior
    if written:
        for t,x,y,h,c in written:
            indices=[i for i,z in enumerate(arc)if z[:2]==(x,y)]
            out.append(dict(home=home,departure=t,x=x,y=y,h=h,read=c,indices=' '.join(map(str,indices)),
                    local_before=prior[0],local_after=post[0],prefix_before=prior[1],prefix_after=post[1],
                    changes_before=prior[2],changes_after=post[2]))
    return out
def analyse(live):
    controls,paths=historical()
    tab=q.table(paths);arc=q.initialArc()
    pref,fields0=fields(live);end=fields0[-1]['t']
    start=board(fields0[0],True)
    watched=targets(seed());need(len(watched)==35)
    route={v[:2]for v in arc}|set(q.small)
    track=watched|route
    original={z:start[z][0]%10 for z in track};digits=original.copy()
    evidence=[];first={};used=set();corr=[];filtered=[];total=defaultdict(int)
    for a in rawEvents(live,end):
        z=(int(a[1]),int(a[2]))
        if z not in track:continue
        t,x,y,h,c,last,u=map(int,a)
        if t<BEGIN or t>=end:continue
        filtered.append((u,t,x,y,h,c,last))
    reads=[];register=[];earlier=0
    for u,trip in groupby(filtered,key=lambda x:x[0]):
        v=list(trip)
        need(u>earlier);earlier=u
        relative=[(t,x,y,h,c)for _,t,x,y,h,c,_ in v]
        old={z:digits[z]for z in q.small}
        for _,t,x,y,h,c,last in v:
            z=x,y
            if z not in watched:continue
            n=project(used)
            if z in SITES:
                if z not in used:
                    need(c==1 and last<BEGIN)
                    first[z]=t;used.add(z)
                    k=SITES.index(z)
                    # Counterfactual next positions on a common incoming pose.
                    p=(x,y,h);right=q.step(p,0);left=q.step(p,1)
                    need(right[:2]!=left[:2])
                    evidence.append(dict(site=z,departure=t,position_clock=t+1,heading=h,read=c,
                        actual=left[:2],alternative=right[:2],before=n,after=project(used)))
                reads.append((t,x,y,h,c,u))
            register.append((u,t,x,y,h,c,n,project(used)))
        if any((x,y) in SITES for t,x,y,h,c in relative):
            pat=''.join(R[old[z]]for z in q.small)
            part=[(t,x,y)for t,x,y,h,c in relative if (x,y)in SITES]
            if pat==q.turns and u<fields0[-1]['last']:
                need([z[1:]for z in part]==[SITES[k] for k in (0,2,3,1)])
                need(part[1][0]-part[0][0]==part[3][0]-part[2][0]==4)
                if all(R[digits[z[:2]]]==R[original[z[:2]]] for z in arc[:416]):
                    need([z[0]-part[0][0]for z in part]==[0,4,827,831])
        corr.extend(changes(digits,arc,relative,u,original))
    if not live:
        links=[tuple(int(r[k])for k in ('t','x','y','h','read','home'))for r in read(pref+'.links')
                 if (int(r['x']),int(r['y']))in SITES]
        need(links==reads)
    timing=calls(live,end,register)
    s34=q.loadInterval(34)
    previous=start.copy()
    cursor=0;rows=[]
    for r in fields0:
        field=board(r,True);t=r['t']
        # Audit all 35 forecast sites and every site on the original route,
        # including repeated reads and last-departure clocks.
        while cursor<len(filtered) and filtered[cursor][1]<t:
            _,clock,x,y,h,c,stamp=filtered[cursor];cursor+=1
            cnt,prev=previous[x,y];need(cnt%10==c and prev-1==stamp)
            previous[x,y]=(cnt+1,clock+1)
        need(all(previous[z]==field[z]for z in track))
        mask=''.join('1'if first.get(z,END)>=BEGIN and first.get(z,END)<t else '0'for z in SITES)
        domain=[q.options(s34[k]%10,field[z][0]-s34[k])for k,z in zip(q.keys,SITES)]
        survivors=[v for v in paths if all(j in vs for j,vs in zip(v,domain))]
        m=len(set(paths[h]for h in survivors))
        need((len(survivors),m)==(tab[mask]['assignments'],tab[mask]['histories']))
        d=lambda z:field[z][0]%10
        rows.append(dict(checkpoint=t,mask=mask,assignments=len(survivors),histories=m,
              local=''.join(R[d(z)]for z in q.small),prefix=next((i for i,p in enumerate(arc[:416])
              if R[d(p[:2])]!=R[original[p[:2]]]),416),changed=sum(R[d(z)]!=R[original[z]]for z in route),
              register_reads=sum(field[z][0]-start[z][0]for z in watched-set(SITES))))
    need(cursor==len(filtered))
    firstRows=[next((r for r in evidence if r['site']==s),dict(site=s,departure='',position_clock='',
             heading='',read='',actual='',alternative='',before='',after=''))for s in SITES]
    print('Physical',rows[-1],'first',list(first.items()),'turn changes',len(corr))
    if corr:print('First',corr[0],'last',corr[-1])
    if not live:
        for name,source in [('choices',controls),('masks',list(tab.values())),('projection',rows),('first',firstRows),
               ('corridor',corr),('readtiming',timing)]:
            dump(B,name+'37',source)
if __name__=='__main__':analyse('--live'in sys.argv)
