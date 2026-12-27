"""Cross-check the counter screen, all affected trips, forecast receipts and complete outer trace."""
from cohort47 import *
from check47 import records,rank,cuts,R,digitfield
from inner47 import checked
import subprocess
def main():
    ranks={int(q['home']):int(q['rank'])for q in parse(out/'outer-ranks.csv')}
    raw=dict(ledger(P/'raw/walk.outer'))
    check(list(raw)==list(ranks))
    events=checked(raw)
    e=[dict(home=v['home'],end=v['end'],trip=v['trip'],name=w[0],clock=w[1],kind=w[2],pose=tuple(w[3]),read=w[4],linked_at_close=v['at_close'][list(Q).index(w[0])])
        for v in events for w in v['events']]
    if e:save('passage',list(e[0]),e)
    print('named target events',Counter((q['name'],q['kind']) for q in e))
    stream=iter(iter_unpack('<QQ20064s',decompress(STORE.read_bytes())))
    count=0
    for u,part in raw.items():
        if not target(part):continue
        t,k,d=next(stream);check(t==u and k==ranks[u])
        buf=bytearray(d);v=H;truth=[]
        for s in range(u,min(B,u+40128)):
            if outer(v):truth.append((s,*v,buf[idx(v)]))
            v=step(buf,v,True)
            if v==H:break
        check(truth==part)
        count+=1
    check(next(stream,None)is None)
    print('outer trips',len(raw),'band sample',count)
    deposits=[s.split() for s in (P/'forecasts/deposited.txt').read_text().splitlines()]
    receipts=(P/'raw/block-receipts.csv').read_text().splitlines()
    check(len(deposits)==len(receipts)==500)
    for j,((name,h,at),r)in enumerate(zip(deposits,receipts),1):
        start,cap,hashed,stamp=r.split(',',3)
        check(int(name)==A+j*gap and cap==name and hashed in ('missing',h))
        check(sha((P/'forecasts/growth'/(name+'.json')).read_bytes())==h)
    blocks=parse(out/'blocks.csv')
    check(len(blocks)==500 and sum(int(a['outer_departures'])for a in blocks)==sum(map(len,raw.values())))
    print('Verified signed-off blocks',len(receipts),'on time',sum('missing'not in x for x in receipts))
if __name__=='__main__':main()
