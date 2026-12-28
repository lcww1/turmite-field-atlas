"""Verify the western example against physical counters, previous departures and the alert board."""
from score60 import *
from observe import board
def main():
    folder=P/'examples/west60'
    t0=57868857053916
    a=next(q for q in records('report/raw/walk')if q['kind']=='A'and q['last']==t0)
    t,d=cuts(R,a)
    check(t==t0 and digitfield(d)==decompress((folder/'home.gz').read_bytes()))
    check(seed()==decompress((folder/'seed.gz').read_bytes()))
    with (folder/'outer.csv').open()as f:
        next(f);visits=[tuple(map(int,a))for a in csv.reader(f)]
    sites={r[1:3]for r in visits if r[1]<=-39}
    check(len(sites)==40)
    cap=58*10**12
    before,after=[board(q,True)for q in records('report/raw/walk') if q['t']in (A,cap)and q['kind'] in ('I','C')]
    state={p:before[p]for p in sites};obs=[]
    with (P/'raw/walk.outer').open()as f:
        next(f)
        for line in f:
            tt=int(line.split(',',1)[0])
            if tt>=cap:break
            z=tuple(map(int,line.split(',')))
            k,x,y,h,c,prev,u=z
            if u==t0:obs.append(z)
            if (x,y)in state:
                check(k>=t0)
                n,last=state[x,y]
                check(n%10==c and last==prev+1)
                state[x,y]=n+1,k+1
    check(visits==obs and state=={p:after[p]for p in sites})
    print('Western trip. Both passages untouched since 55T, all 40 site histories matched through 58T.')
    w=P/'examples/westReturn60'
    for name in ('seed.gz','home.gz','outer.csv'):
        check((w/name).read_bytes()==(folder/name).read_bytes())
    second=59503151275152
    d=decompress((w/'return.gz').read_bytes());L=ring(d)
    check(len(L)==1012)
    with (w/'return.csv').open()as f:
        next(f);natural=[tuple(map(int,line))for line in csv.reader(f)]
    with (P/'raw/walk.outer').open()as f:
        next(f);check(natural==[tuple(map(int,line.split(',')))for line in f if line.endswith(',59503151275152\n')])
    end=board(next(q for q in records('report/raw/walk')if q['kind']=='C' and q['t']==B),True)
    seen={}
    for t,x,y,h,c,prev,u in natural:
        if x<=-39:
            if (x,y)not in seen:check(prev<t0+988)
            seen[x,y]=(c,t)
    for p,(c,t)in seen.items():
        check(end[p][0]%10==(c+1)%10 and end[p][1]==t+1)
    check([end[-39,y][0]%10 for y in (4,5,-8,-7)]==[7,5,8,5])
    print('14-move repeats. Both natural passages matched. All',len(seen),'cells unchanged through the stop.')
if __name__=='__main__':main()
