"""Retrospective longest-side timing. These diagnostics were not part of the forecast."""
from pathlib import Path
from bisect import bisect_right
import csv
from crossing import read,save,FIT,END

def bracket(sides,first,last):
    times=[sides[s] for s in range(first+1,last+1)]
    assert all(FIT<t<=END for t in times) and all(a<b for a,b in zip(times,times[1:]))
    length=(END-FIT)//100
    # It suffices to end the interval at a jump or at the first allowed clock.
    high=-(10**20)
    for edge in [FIT+length]+[t for t in times if t>FIT+length]:
        n=bisect_right(times,edge)-bisect_right(times,edge-length)
        if n>high:
            high,lo,hi=n,edge-length,edge
    assert sum(lo<t<=hi for t in times)==high
    i=(len(times)+1)//2
    return dict(increments=len(times),first_t=times[0],half_t=times[i-1],final_t=times[-1],
                no_more_increases=END-times[-1],best_start=lo,best_end=hi,in_1_percent=high,
                fraction=f'{high/len(times):.6f}')

def score(raw,out):
    summary=[]
    additional=[]
    table={(int(p['n']),int(p['K'])):p for p in read(out/'panel.csv')}
    sample={(q['rule'],int(q['t'])):q for q in read(out/'samples.csv')}
    for n,k in [(14,5),(14,9),(14,10),(14,13),(15,6),(15,8),(15,10),(15,11),(15,14)]:
        r=table[n,k];w=r['rule']
        a,b=int(r['side10']),int(r['side100'])
        if (n,k) in ((14,5),(15,6),(15,8)):
            source='extra literal'
            vals=read(raw/'passage'/(w+'.csv'))
            sides={};checked=0
            for q in vals:
                s=max(int(q['width']),int(q['height']));t=int(q['t'])
                if q['arrival']=='1':
                    assert s==len(sides)+2
                    sides[s]=t
                    additional.append(dict(n=n,K=k,side=s,t=t,visited=q["visited"]))
                if q['arrival']=='0' and (w,t)in sample:
                    assert all(sample[w,t][j]==q[j] for j in q if j!='arrival')
                    checked+=1
            assert checked==6 and len(sides)==b-1 and max(j for j,t in sides.items() if t<=FIT)==a
        elif w.startswith('LRR'):
            source='crossing log'
            with (raw/'late'/(w+('.sides' if (n,k)==(15,10) else '.csv'))).open() as f:
                sides={int(q[0]):int(q[1]) for q in csv.reader(f) if q[0]!='side'}
            if (n,k)==(14,9):assert (sides[441],sides[750])==(39204132066,39207008324)
        else:
            source='induction'
            key,origin=('square14',512319) if n==14 else ('square15-K11',519304)
            g=read(out/key/'extents.csv')
            sides={}
            for s in range(a,b+1):
                j,h=divmod(s-257,4)
                base=origin+16316*j+128*j*(j-1)
                sides[s]=base+(int(g[2*h-1]['time'])+j*int(g[2*h-1]['extra']) if h else 0)
        assert max(sides)==b and sides[a]<=FIT<sides[a+1] and sides[b]<=END
        summary.append(dict(n=n,K=k,source=source,**bracket(sides,a,b)))
    save(out/'onset.csv',summary)
    save(out/'passage-events.csv',additional)
