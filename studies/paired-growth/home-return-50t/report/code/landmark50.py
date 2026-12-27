"""Common follow-up from closing home. The 10B landmark is fixed across tests."""
from cohort47 import *
from collections import defaultdict
def table(waiting,reads,stop):
    traced=defaultdict(list)
    for q in reads:traced[int(q['opening'])].append((int(q['clock']),int(q['digit'])))
    cases=[];rows=[]
    for q in waiting:
        t=int(q['opening']);h=int(q['close']);p=traced[t]
        check(stop-h==int(q['horizon']) and p==sorted(set(p)))
        check(all(h<=a<stop for a,c in p))
        sw=[a for a,c in p if c in (0,4)]
        check(len(sw)<=1 and (not sw or p[-1][0]==sw[0]))
        check(q['first']==(str(p[0][0]-h) if p else '')and q['wait']==(str(sw[0]-h)if sw else ''))
        for left,right in [(10,100),(10,250),(10,500),(100,500)]:
            if stop-h<right*10**9 or sw and sw[0]-h<left*10**9:continue
            hit=bool(sw and sw[0]-h<right*10**9)
            cases.append(dict(opening=t,home=int(q['home']),close=h,left=left,right=right,price=int(q["price_min"]),
                 trip=int(q['winning_home'])if hit else '',early=int(bool(p and p[0][0]-h<10**10)),hit=int(hit)))
    for left,right in [(10,100),(10,250),(10,500),(100,500)]:
        batch=[r for r in cases if (r['left'],r['right'])==(left,right)]
        first={};matched=set()
        for r in sorted(batch,key=lambda r:r['opening']):first.setdefault(r['home'],r)
        for label,group in [('all',batch),('1-5',[r for r in batch if r['price']<=5]),('6+',[r for r in batch if r['price']>=6]),('first',list(first.values()))]:
            for touch in [1,0]:
                sub=[r for r in group if r['early']==touch]
                rows.append(dict(end=stop,left=left,right=right,band=label,early=touch,total=len(sub),success=sum(r['hit']for r in sub),
                         trips=len({r['home']for r in sub}),winners=len({r['trip']for r in sub if r['hit']})))
    return cases,rows
def main():
    rows=[]
    for j in (46,47,50):
        src=P/'reference' if j!=50 else out
        c,s=table(*[parse(src/f'{k}{j}.csv')for k in ('waiting','touches')],j*10**12)
        if j!=50:
            check([(r['success'],r['total'])for r in s[:2]]=={46:[(21,24),(13,23)],47:[(20,22),(12,24)]}[j])
        rows+=s
    save('landmarks',list(c[0]),c);save('exposure',list(rows[0]),rows)
    for r in s:
        if r['band']in ('all','first'):print('follow',*(r[k]for k in ('left','right','band','early','success','total')))
if __name__=='__main__':main()
