"""Independently tabulate the preregistered landmark from physical touch records."""
from cohort47 import *
from collections import defaultdict
from fractions import Fraction
def comparison(records,traces,cut):
    groups=defaultdict(list)
    for r in traces:groups[int(r["opening"])].append(r)
    primary=[];look=10**11
    for q in records:
        t=int(q['opening']);end=int(q['close'])
        check(int(q['horizon'])==cut-end)
        path=groups[t]
        elapsed=[int(r['clock'])-end for r in path]
        switches=[x for x,r in zip(elapsed,path) if int(r['digit']) in (4,0)]
        check(elapsed==sorted(set(elapsed)) and all(0<=x<cut-end for x in elapsed))
        check(len(switches)<=1 and (not switches or switches[0]==elapsed[-1]))
        check(bool(switches)==bool(int(q['joined'])))
        check(q['first']==(str(elapsed[0]) if elapsed else '') and q['wait']==(str(switches[0])if switches else ''))
        if cut-end<look or switches and switches[0]<gap:continue
        primary.append(dict(opening=t,home=int(q['home']),start=end,early=int(any(x<gap for x in elapsed)),
                       price=int(q['price_min']),joined=int(any(x<look for x in switches)),
                       win_home=q['winning_home']if switches and switches[0]<look else ''))
    summary=[]
    for label,ok in [('all',lambda r:True),('1-5',lambda r:r['price']<=5),('6+',lambda r:r['price']>=6)]:
        for contact in [1,0]:
            m=[r for r in primary if r['early']==contact and ok(r)]
            wins=[r for r in m if r['joined']]
            summary.append(dict(price=label,contact=contact,joined=len(wins),cases=len(m),
                   trips=len(set(r['home']for r in m)),distinct_winning_trips=len(set(r['win_home']for r in wins))))
    return primary,summary
def main():
    combined=[]
    for j in [46,47]:
        counts,s= comparison(*(parse((out if j==47 else P/'reference')/(name+str(j)+'.csv')) for name in ['waiting','touches']),j*10**12)
        if j==46:check([(r['joined'],r['cases'])for r in s[:2]]==[(21,24),(13,23)])
        else:
            save('landmark',list(counts[0]),counts)
            official=parse(out/'horizons47.csv')
            check([(int(q['joined']),int(q['cases']))for q in official if q['measure']=='contact']==[(r['joined'],r['cases'])for r in s[:2]])
        delta=100*(Fraction(s[0]['joined'],s[0]['cases'])-Fraction(s[1]['joined'],s[1]['cases']))
        print('Early / none',j,[(r['joined'],r['cases'])for r in s],round(float(delta),2),'percentage points')
        combined += [dict(end=j,**r)for r in s]
    save('strata',list(combined[0]),combined)
if __name__=='__main__':main()
