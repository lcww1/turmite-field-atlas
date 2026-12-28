"""Follow-up on the repeated failures of marker 211. Check the interval before the burst."""
from panel60 import *
import csv
from observe import board
def main():
    live='--through' in sys.argv
    if live:
        seq=[r for j in [170,280,286,287]for r in json.loads((folder/f'{j}.json').read_bytes())['rows'] if r['id']==211]
        chunks=[decompress((folder/f'{j}.gz').read_bytes())for j in [170,280,286,287]]
    else:
        seq=[r for r in parse(out/'panelTrips60.csv')if r['id']=='211']
        chunks=[decompress((P/'witness/panel60.gz').read_bytes())]
    check(len(seq)==618)
    oldest,second,final=seq[0],seq[1],seq[-1]
    t0=int(oldest['home']);lo=int(oldest['close']);hi=int(second['home'])
    s=57859800081812;stop=int(final['read']);mark=(-36,7,3)
    check(lo==56694279172456 and hi==57797625737028 and stop==57860529984495)
    subset=[r for r in seq if int(r['home'])>=s]
    times=[int(r['home']) for r in subset if int(r['duration'])==4]
    wanted=set(times+[t0,hi])
    boards={u:d for blob in chunks for u,k,d in iter_unpack('<QQ20064s',blob)if u in wanted}
    z=P/'examples/burst60'
    check(len(times)==168 and decompress((z/'squares.gz').read_bytes())==b''.join(boards[t]for t in times))
    check(decompress((z/'start.gz').read_bytes())==boards[s])
    expected=[(int(r['home']),int(r['close']),int(r['trip'])-int(subset[0]['trip'])+1,int(r['joins']),int(r['connected']))for r in subset]
    with (z/'affected.csv').open()as f:check(expected==[tuple(map(int,line))for line in csv.reader(f)])
    b=bytearray(boards[t0]);p=H
    for i in range(lo-t0):p=step(b,p,True)
    C=ring(b,mark);sites={v[:2]for v in C}
    check(p==H and len(C)==8 and len(sites)==7 and radi(C)==34 and all(outer(v)for v in C))
    seen=[];visits=[]
    before,after=[board(r,True)for r in records('report/raw/walk')if r['kind']in ('I','C') and r['t']in (A,58000000000000)]
    prior={p:before[p]for p in sites}
    with (P/'raw/walk.outer').open()as f:
        next(f)
        for line in f:
            t=int(line.split(',',1)[0])
            if t>=58000000000000:break
            t,x,y,h,c,prev,u=map(int,line.split(','))
            if s<=t<=stop:seen.append((t,x,y,h,c))
            if (x,y)in sites:
                n,last=prior[x,y]
                check(last-1==prev and n%10==c)
                prior[x,y]=(n+1,t+1)
                if lo<=t<hi:
                    v=(x,y,h);check(c==b[idx(v)]and c not in (0,4))
                    step(b,v,True);check(C==ring(b,mark))
                    visits.append(dict(clock=t,x=x,y=y,h=h,digit=c,previous=prev,home=u))
    check(len(visits)==5 and prior=={p:after[p]for p in sites} and ring(boards[hi],mark)==C)
    check(all(b[idx(v)]==boards[hi][idx(v)]for v in C))
    with (z/'outer.csv').open()as f:check(len(seen)==727 and seen==[tuple(map(int,line))for line in csv.reader(f)])
    if not live:save('quiet',list(visits[0]),visits)
    print('Marker 211. Gap',hi-lo,'moves,',len(visits),'visits, no turn changes. All continuous replay inputs and reads agree.')
if __name__=='__main__':main()
