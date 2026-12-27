"""Small, dependency-free tabulations for the 45–46 trillion report."""
from pathlib import Path
from collections import Counter
from statistics import median
import csv
P=Path(__file__).resolve().parents[1]
def data(name):
    with (P/'data'/(name+'46.csv')).open()as f:return list(csv.DictReader(f))
def n(v,key):return int(v[key])
def summary():
    for k in ('test','scope','horizons','radiusTest'):
        group=data(k)
        print(k,*group[0].keys())
        for z in group:print(*z.values())
    for k in ('timing','connectionTiming','readtiming'):
        rows=data(k)
        print(k,len(rows),Counter((r['kind'],r.get('ahead',r.get('ahead_in_sample')))for r in rows))
    p=data('passage')
    print('Poses',Counter((r['name'],r['kind'])for r in p))
    trips=data('fiveTrips')
    print('Screened trips',len(trips),'inner',sum(r['outer_reads']=='0'for r in trips))
    e=data('edits');w=data('waiting')
    m=[r for r in w if r['wait']!='']
    assert all(r['opening']==s['opening'] and r['wait']==s['natural']for r,s in zip(w,e,strict=True))
    print('Tracked, touched, connected',len(w),sum(r['first']!=''for r in w),len(m))
    for k in ('price','quota'):
        print(k,'hits, sole hits, unique calls, median ties',
            sum(n(r,k+'_hit') for r in m),sum(r[k+'_ties']==r[k+'_hit']=='1'for r in m),
            sum(r[k+'_ties']=='1' for r in m),median(n(r,k+'_ties')for r in m))
    print('Natural winners',Counter((n(r,'winning_quota')==1,n(r,'winning_approach')==0)for r in m))
    print('Switch timing, min median max',*[f([n(r,'wait')for r in m])for f in (min,median,max)])
    print('First takes over half',sum(2*n(r,'first')>n(r,'wait')for r in m))
    print('Last gap takes over half',sum(2*n(r,'last_gap')>n(r,'wait')for r in m))
    print('Already prepared, changed turn on approach',sum(r['winning_quota']=='1'for r in m),sum(n(r,'closing_route_updates')>0 for r in m))
    print('One closer, earlier, different entrance, censored to observed',
        sum(int(r['saved']or 0)>0 for r in e),sum(r['different']=='1'for r in e),sum(r['natural']==''and r['one']!=''for r in e))
    print('Ready, already earliest, censored to observed',sum(r['first']==r['wait']for r in m),sum(r['natural']==''and r['ready']!=''for r in e))
    for stage in ('grid','winner'):
        rows=[r for r in data('repriced')if r['stage']==stage]
        print(stage,len(rows),len({r['opening']for r in rows}),'outside/local signs',Counter(tuple((n(r,k)>0)-(n(r,k)<0)for k in ('external','local'))for r in rows))
    q=data('forwardRadius')
    print('Forward windows',len(q),'radii',min(n(r,'radius')for r in q),max(n(r,'radius')for r in q))
    print('Guard control',Counter((r['t'],r['x'],r['y'],r['c'],r['edit'])for r in data('different')))
    print('Paired',len(data('paired')),'status',Counter(r['status']for r in data('eligibility')))
    print('Follow-up',sum(bool(r['arrival'])for r in data('followups')),'repeats',sum(r['repeated']=='1'for r in data('followups')))
if __name__=='__main__':summary()
