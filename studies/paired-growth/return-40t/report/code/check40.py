"""Reconcile the advance transcript with the physical run.
Compare complete trips at each cut and the per-write changes on the selected trips.
No code from the generator is used for the actual event comparisons.
"""
import sys,json,hashlib
from datetime import datetime
from pathlib import Path
from collections import Counter
from archive33 import rank
from guards import R,H,cuts,digitfield,need,records,read
from race29 import dump
from circuit27 import chain
from named33 import extract
T=39*10**12
STEP=10**10
STOP=T+100*STEP
P=Path('report')
N=('centre','western','marker')
Q=dict((n,p)for n,p,_ in chain.TARGETS)
F=P/'forecasts'
def data(name):
    return [json.loads(v)for v in (F/name).read_text().splitlines(keepends=True) if v.endswith('\n')]
def sha(d):return hashlib.sha256(d).hexdigest()
def observed():
    items,ranks,n,end=extract(P/'data','current')
    e,s=chain.analyse(items)
    truth={}
    for u,v,k,d in items:
        f=d.copy();tr=chain.home(f)
        rows=[[r['target'],r['clock'],r['event'],list(r['site']),r['read']]for r in s if r['home']==u]
        for j,z in enumerate(tr):
            for key,q in Q.items():
                if z[:3]==q:rows.append([key,u+j,'read',list(q),z[3]])
        close=[int(H in chain.ring(f,Q[key]))for key in N]
        if rows:
            truth[u]=dict(home=u,end=v,trip=ranks[u]+1,events=sorted(rows,key=lambda z:(z[1],z[0])),
                    at_close=close,before=sha(d),after=sha(f),type="event")
    return truth,n,end
def iso(s):return datetime.fromisoformat(s)
def main(live):
    prefix='work/run/walk' if live else 'report/raw/walk'
    raw={r['t']:r for r in records(prefix) if r['kind'] in ('I','C')}
    calls=data('advance40.jsonl');samples=data('observations.jsonl')
    mirror=Path('work/mirror.log') if live else F/'mirror.txt'
    times={int(z.split(',')[1]):z.split()[0] for z in mirror.read_text().splitlines() if ' C,' in z}
    rows=[];blocks=[];events={};leads=[]
    last=0
    for i,row in enumerate(calls):
        if i>=len(samples):
            need(live);break
        c=row['call'];q=samples[i]
        need(q['index']==i and iso(row['at'])<=iso(q['requested'])<=iso(q['received']))
        if c['type']=='block':
            t=c['checkpoint']
            if t not in raw or t not in times:need(live);break
            r=raw[t]
            home,f=cuts(R,r)
            need((t,home,rank(r),sha(digitfield(f)))==(T+STEP*(1+len(blocks)),c['home'],c['rank'],c['board']),'checkpoint',t)
            need(c['inner']>=last)
            last=c['inner']
            blocks.append(t)
            clock=t;label='block'
        else:
            need(c['type']=='event' and c['home'] not in events)
            events[c['home']]=c
            clock=c['events'][0][1]
            t=T+STEP*(1+(clock-T)//STEP)
            if t not in times and live:continue
            if t not in times:need(t>STOP);continue
            label='trip'
        lead=round((iso(times[t])-iso(row['at'])).total_seconds(),3)
        leads.append(lead)
        rows.append(dict(index=i,kind=label,clock=clock,call=row['at'],after_checkpoint=q['checkpoint'],
            after_link=q['link'],ahead_in_sample=int(max(q['checkpoint'],q['link'])<clock),
            observed=times[t],lead_seconds=lead))
    print('Matched blocks',len(blocks),'through',blocks[-1] if blocks else T,'ahead of mirror',sum(x>0 for x in leads),
          'later sample still behind',sum(x['ahead_in_sample']for x in rows),'of',len(rows))
    if live:return
    need(len(calls)==len(samples) and len(blocks)==100 and len(times)==100)
    truth,n,end=observed()
    need(n==rank(raw[STOP]) and end==cuts(R,raw[STOP])[0])
    completed={k:v for k,v in events.items()if v['end']<=end}
    need(truth==completed,'unequal event sets',set(truth)^set(completed))
    late=[k for k in events if k not in completed]
    need(all(k==end for k in late))
    if late:
        # A partial trip is outside the complete-trip score. Check its prefix separately.
        u=late[0];_,f=cuts(R,raw[STOP]);d=digitfield(f)
        tr=d.copy();m=chain.home(tr)
        e,s=chain.analyse([(u,u+len(m),7,d)])
        actual=[[r['target'],r['clock'],r['event'],list(r['site']),r['read']] for r in s if r['clock']<STOP]
        actual+=[[name,u+i,'read',list(p),m[i][3]] for i in range(STOP-u) for name,p in Q.items()if m[i][:3]==p]
        need(sorted(actual)==sorted(z for z in events[u]['events'] if z[1]<STOP))
    links=read(P/'raw/walk.links')
    receipts={int(r["home"]):r for r in read(F/'receipts.csv')}
    timing=[]
    for i,r in enumerate(calls):
        c=r['call'];u=c['home']
        if c['type']!='event' or u>=end:continue
        nxt=next((x for x in links if int(x['t'])>=u),None)
        if nxt:
            receipt=receipts[u]
            need((nxt['kind'],nxt['t'])==(receipt['kind'],receipt['clock']))
            # Retain both original timing conditions. A late event fails the
            # advance test even when the complete physical replay agrees.
            early=iso(receipt['received'])>iso(r['at'])
            behind=max(samples[i]['checkpoint'],samples[i]['link'])<u
            timing.append(dict(home=u,called=r['at'],receipt=receipt['received'],
                before_receipt=int(early),sample_behind=int(behind),passed=int(early and behind)))
    need(len(timing)==len(receipts))
    dump(P/'data','advance-test40',timing)
    print('Calls before receipt with sample still behind',sum(q['passed'] for q in timing),'of',len(timing))
    if '--require-advance' in sys.argv:need(all(q['passed']for q in timing))
    dump(P/'data','timing40',rows)
    print('Trip records',len(truth),'complete trips',n,'through',end,'partial',STOP-end)
    print('Events',Counter((z[0],z[2])for v in truth.values()for z in v['events']))
    print('Mirror lead range (seconds)',min(leads),max(leads))
if __name__=='__main__':main('--live' in sys.argv)
