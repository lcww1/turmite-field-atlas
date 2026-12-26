"""Match repeated enlargements by every pose in cyclic order.
This separate 40–45T sample is descriptive. Each pair is a single link.
"""
import itertools
from barrier45 import *
import history45, repeat45
def summarize(sample,items,stop=B):
    controls_by_clock={}
    for item in sample:
        rec,copy=controls(item)
        if rec['status']=='kept':
            u=rec['opening']
            check(u not in controls_by_clock)
            controls_by_clock[u]=(item,copy)
    f=repeat45.compare_followups(controls_by_clock,items,stop)
    pairs=[r for r in f if r['repeated']==1]
    used={r[k]for r in pairs for k in ('opening','next_switch')}
    selected=[controls_by_clock[t][0]for t in sorted(used)]
    _,cost,_=compare(selected,cert=True)
    values={r['opening']:r for r in cost}
    links={r['opening']:r['next_switch'] for r in pairs}
    # No fusion of two different enlarged cycles at the same subsequent cut.
    check(len(set(links.values()))==len(links))
    rows=[];paths=[]
    for r in pairs:
        u,v=r['opening'],r['next_switch']
        first,second=values[u],values[v]
        a=controls_by_clock[u][0];b=controls_by_clock[v][0]
        check(set(a[3])<set(b[3])<set(b[4])and a[6]<=b[0]['home'])
        row=dict(opening=u,again=v,first=first['pose'],second=second['pose'],
            n0=len(a[3]),n1=len(a[4]),n2=len(b[4]),wait=r['wait'],
            first_original_read=r['arrival'])
        # On both second boards the previous enlarged orbit, containing
        # the first targets, reaches them for free. Score the same targets
        # explicitly as a check on that equivalence.
        for k,name in enumerate(['turns','visits']):
            p=first[name+'_control'];q=first[name+'_actual']
            s=second[name+'_control'];t=second[name+'_actual']
            check(costs(controls_by_clock[v][1],a[3],k)[0]==s and costs(b[5],a[3],k)[0]==t)
            row.update({name+'_'+key:num for key,num in [('before1',p),('after1',q),('before2',s),
                ('after2',t),('growth1',q-p),('between',s-q),('growth2',t-s),
                ('paired_sum',(q-p)+(t-s)),('overall',t-p)]})
        rows.append(row)
    for u in sorted(set(links)-set(links.values())):
        series=[u]
        while series[-1] in links:
            v=links[series[-1]];check(v>series[-1]);series.append(v)
        sizes=[values[u]['original']]+[values[t]['closing']for t in series]
        paths.append(dict(start=u,count=len(series),openings=' '.join(map(str,series)),
            sizes=' '.join(map(str,sizes)),duration=series[-1]-u))
    check(sum(r['count']-1 for r in paths)==len(rows))
    print('Retained',len(f),'rejoined',sum(r['next_switch']!=''for r in f),
        'read',sum(r['arrival']!=''for r in f),'consecutive',len(rows),'chains',Counter(r['count']for r in paths))
    for name in ('turns','visits'):
        for stage in ('growth1','between','growth2','paired_sum','overall'):
            x=[r[name+'_'+stage]for r in rows]
            print(name,stage,'lower same higher sum',sum(a<0 for a in x),x.count(0),sum(a>0 for a in x),sum(x))
    return f,rows,paths,cost
def main(choices):
    events=itertools.chain(history45.prior_sample(),(a for a,_ in choices.values()))
    ledger_all=itertools.chain(history45.prior_events(),ledger(P/'raw/walk.outer'))
    groups=summarize(events,ledger_all)
    for k,rows in zip(['longFollow','links','chains','chainCosts'],groups):
        save(k,list(rows[0]),rows)
if __name__=='__main__' and '--preview'in sys.argv:
    a,b,c,d=summarize(history45.prior_sample(),history45.prior_events(),A)
    print(max(c,key=lambda x:x['count']))
    print(max(b,key=lambda x:x['visits_paired_sum']))
    print(min(b,key=lambda x:x['visits_paired_sum']))
