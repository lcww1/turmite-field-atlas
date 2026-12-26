"""Survey all touched upper squares in the outer band, without looking ahead.
Count a square once per trip that changes one of its turns. Also follow fixed
heading pairs through the next distinct circuit lengths while the anchor
sites remain unread. Never infer connectivity inside radius 27."""
import csv,sys,struct
from itertools import groupby
from collections import Counter
from pathlib import Path
W=132;N=20064;A=N//2
delta=(W,1,-W,-1)
def need(b):
    if not b:raise ValueError('outer replay failed')
def ix(x,y):return (76+y)*W+55+x
def xy(j):return j%132-55,j//132-76
def flip(j):return (151-j//W)*W+j%W
def radius(j):
    x,y=xy(j);return max(abs(x),y,-1-y)
band=[radius(j)>=27 for j in range(N)]
def turn(c):return -1 if 1<=c<=4 else 1
def route(d,p,limit):
    j,h=p;q=[]
    while True:
        if not (A<=j<N and band[j] and 0<j%W<W-1 and j//W<151):return ()
        q.append((j,h))
        h=(h+turn(d[j]))%4;j+=delta[h]
        if (j,h)==p:return tuple(q)
        if len(q)>=limit:return ()
def links(path):
    return {p[0] for p in path}
def fields(r):
    with (r/'walk.csv').open() as f:cuts=list(csv.DictReader(f))
    need(all(int(q['side'])==152 and q['kind'] in ('A','I','C') for q in cuts))
    cuts=[q for q in cuts if q['kind'] in ('I','C')]
    need(len(cuts)==101)
    def load(q):
        with (r/'walk.bin').open('rb')as f:
            f.seek(int(q['off']));a=list(struct.iter_unpack('<QQ',f.read(int(q['len']))))
        need(len(a)==N and sum(x[0]for x in a)==int(q['t']))
        return list(map(list,zip(*a)))
    return cuts,load(cuts[0]),load(cuts[-1])
def csvout(p,rows):
    with p.open('w',newline='') as f:
        if not rows:return
        w=csv.DictWriter(f,list(rows[0]),lineterminator='\n');w.writeheader();w.writerows(rows)
def study(r,out):
    cuts,(counts,last),(finish,tail)=fields(r)
    begin=int(cuts[0]['first']);end=int(cuts[-1]['last'])
    if all(int(cuts[-1][v])==0 for v in ('x','y','h')):end=int(cuts[-1]['t'])
    d=[n%10 for n in counts]
    for j in range(A,N):
        if band[j]:need(d[j]==d[flip(j)])
    live={};hits=[];stats=Counter();prev=0
    def events():
        nonlocal prev
        with (r/'walk.outer').open()as f:
            need(next(f).strip()=='t,x,y,h,colour,previous,home')
            for line in f:
                t,x,y,h,c,stamp,u=map(int,line.split(','))
                j=ix(x,y)
                need(prev<t and band[j] and last[j]-1==stamp and c==counts[j]%10 and begin<=u<end)
                counts[j]+=1;last[j]=t+1
                prev=t
                yield u,j,h,c,t
    for u,g in groupby(events(),lambda a:a[0]):
        rows=list(g);stats['outer_trips']+=1
        touched={j for _,j,*_ in rows}
        switches={j for _,j,h,c,t in rows if c in (0,4)}
        for p in list(live):
            if p[0] in touched:
                stats['read_after_'+str(8 if len(live[p][1])==1 else 20)]+=1
                del live[p]
        squares=set()
        for j in switches:
            if j<A:continue
            x,y=xy(j)
            for h in ((x+y)%2,2+(x+y)%2):
                q=route(d,(j,h),4)
                if len(q)==4:squares.add(tuple(sorted(q)))
        for _,j,h,c,t in rows:
            need(d[j]==c);d[j]=(c+1)%10
        for j in touched:need(d[j]==d[flip(j)])
        if not switches:continue
        stats['touched4']+=len(squares)
        for p,(sites,starts,anchor)in list(live.items()):
            if sites.isdisjoint(switches):continue
            q=route(d,p,32);s=len(q)
            prior=8 if len(starts)==1 else 20
            if s==prior:
                live[p]=(links(q),starts,anchor)
                continue
            del live[p]
            if s==20 and prior==8:
                stats['anchors20']+=1
                live[p]=(links(q),starts+(u,),anchor)
            elif s==32 and prior==20:
                stats['anchors32']+=1
                j,h=p;x,y=xy(j)
                lower=(-h-turn(d[j]))%4
                hits.append(dict(first=starts[0],second=starts[1],third=u,x=x,y=y,h=h,lower=lower,square=anchor))
            else:stats['other_or_censored_'+str(prior)]+=1
        for sq in sorted(squares):
            qualifying=0
            for p in sq:
                j,h=p
                if j in touched:continue
                stats['unread4']+=1
                q=route(d,p,8)
                if len(q)!=8:continue
                need(p not in live)
                stats['anchors8']+=1;qualifying+=1
                live[p]=(links(q),(u,),min(4*k+b for k,b in sq))
            stats['squares8']+=int(qualifying>0)
    for j in range(N):
        if band[j]:need(counts[j]==finish[j] and last[j]==tail[j])
    for _,starts,_ in live.values():stats['pending_'+str(8 if len(starts)==1 else 20)]+=1
    need(stats['anchors8']==stats['read_after_8']+stats['other_or_censored_8']+stats['anchors20']+stats['pending_8'])
    need(stats['anchors20']==stats['read_after_20']+stats['other_or_censored_20']+stats['anchors32']+stats['pending_20'])
    stats['squares32']=len({(r['first'],r['square']) for r in hits})
    stats['triples']=len({(r['first'],r['second'],r['third']) for r in hits})
    stats['complete']=int(cuts[-1]['homes'])-int(tuple(int(cuts[-1][v])for v in ('x','y','h'))!=(0,0,0))
    for k in ['anchors8','anchors20','anchors32','pending_8','pending_20','read_after_8','read_after_20','other_or_censored_8','other_or_censored_20']:stats[k]+=0
    stats['sites32']=len({(r['x'],r['y']) for r in hits})
    csvout(out.with_suffix('.csv'),[dict(start=begin,end=end,**stats)])
    csvout(out.with_suffix('.hits.csv'),hits)
    print(out,dict(stats),flush=True)
if __name__=='__main__':study(Path(sys.argv[1]),Path(sys.argv[2]))
