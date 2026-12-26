"""Exploratory equal-exposure comparison. Keep the two epochs separate.
Only use the next 100 billion moves. Match unit cost to compare visit
prices and vice versa. Include censored observations and count ties.
"""
from barrier45 import *
import history45,repeat45,price45
from itertools import combinations
LIMIT=10**11
def prior():
    keep={}
    for e in history45.prior_sample():
        rec,g=controls(e)
        if rec['status']=='kept':keep[rec['opening']]=(e,g)
    rows=[]
    for u,(e,g)in sorted(keep.items()):
        old=set(e[3]);f=e[5]
        rows.append(dict(opening=u,turns_actual=price45.search(f,old,False),
                          visits_actual=price45.search(f,old,True)))
    save('contextCosts',list(rows[0]),rows)
    print('Historical scores',len(rows))
def measure():
    p={int(r['opening']):(int(r['turns_actual']),int(r['visits_actual']))
       for file in ('contextCosts','paired')for r in parse(out/(file+'45.csv'))}
    rows=[]
    for item in parse(out/'longFollow45.csv'):
        opening=int(item['opening']);t=int(item['close']);stop=A if opening<A else B
        u,v=p.pop(opening)
        if int(item['tracked'])==0 or t+LIMIT>stop:continue
        record=dict(era='40-44' if stop==A else '44-45',opening=opening,home=int(item['home']),
                    start=t,turns=u,visits=v)
        for key,name in [('wait','join'),('delivery_wait','read')]:
            # Values past the common window are administratively censored.
            x=int(item[key])if item[key]else LIMIT+1
            record[name]=x if x<=LIMIT else ''
        rows.append(record)
    check(not p)
    save('windows',list(rows[0]),rows)
    res=[]
    for era in ('40-44','44-45'):
        sample=[r for r in rows if r['era']==era]
        for name in ('join','read'):
            observed=sum(r[name]!='' for r in sample)
            for a,b in [('visits','turns'),('turns','visits')]:
                small=large=same=none=0
                for x,y in combinations(sample,2):
                    if x[b]!=y[b] or x[a]==y[a]:continue
                    # Only compare disjoint observation windows, including
                    # for a pair of trips visiting different circuits.
                    if abs(x['start']-y['start'])<LIMIT:continue
                    if x[a]>y[a]:x,y=y,x
                    if x[name]==y[name]=='':
                        none+=1;continue
                    lo=x[name]or LIMIT+1;hi=y[name]or LIMIT+1
                    small+=lo<hi;large+=hi<lo;same+=hi==lo
                row=dict(era=era,event=name,price=a,match=b,openings=len(sample),observed=observed,
                        cheaper_first=small,pricier_first=large,tied=same,both_censored=none)
                res.append(row)
                print(era,name,a,'observed',observed,len(sample),'cheap first / dear first / tie / censored',small,large,same,none)
    save('direction',list(res[0]),res)
if __name__=='__main__':
    if '--prior'in sys.argv:prior()
    else:measure()
