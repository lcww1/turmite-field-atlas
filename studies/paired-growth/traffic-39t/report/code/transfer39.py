"""Combine the completed home-to-home blocks, with exact event totals."""
from exchange39 import *
from race29 import dump
from collections import Counter
from gzip import decompress
import hashlib
P=ROOT/'data'
def combine(i):
    a=(F/str(i)).read_bytes()
    head,raw=a.split(b'\n\n',1)
    lines=head.splitlines();n,small,L,R,bothL,bothR,exL,exR=map(int,lines[0].split())
    rows=[]
    for line in lines[1:]:
        d,m,f,t,u,e=map(int,line.split())
        need(m>=12 and m%8==4 and t<=u and e<=f and (d or not e))
        rows.append(dict(block=i,hand='R'if d else'L',moves=m,count=f,first=t,last=u,eight=e))
    hits=sum(q['count']for q in rows)
    total=dict(block=i,trips=n,squares=small,left=L,right=R,left_both=bothL,right_both=bothR,
            transfers=hits,with388=sum(q['count']for q in rows if q['moves']==388),
            same_digits=sum(q['eight']for q in rows if q['moves']==388),
            bytes_sha256=hashlib.sha256(a).hexdigest())
    need(0<=hits<=L+R-bothL-bothR<=small<=n)
    return total,rows,raw,exL,exR
def main():
    live='--live'in sys.argv;chk='--check'in sys.argv
    prefix='work/run/walk'if live else 'report/raw/walk'
    a=[r for r in records(prefix)if r['kind']in ('I','C')]
    blocks=[];lengths=[]
    samples=list(struct.iter_unpack('<Qb10032s',decompress((ROOT/'examples/swap39.gz').read_bytes())))
    line,b=subprocess.check_output(['work/probe39'],input=digitfield(board(seed()))).split(b'\n',1)
    need(samples[2]==(int(line),1,b[10032:])and len(b)==20064)
    if not live:need(len(a)==101)
    if chk and '--exchange'not in sys.argv:
        stored=read(P/'exchanges39.csv');allrows=read(P/'lengths39.csv')
    for i,(p,q)in enumerate(zip(a,a[1:])):
        if live and not (F/str(i)).is_file():break
        u=cuts(R,p)[0];v,y=cuts(R,q)
        if chk and '--exchange'not in sys.argv:
            total={k:(s if k=='bytes_sha256'else int(s))for k,s in stored[i].items()}
            rs=[{k:(s if k=='hand'else int(s))for k,s in r.items()}for r in allrows if int(r['block'])==i]
        else:
            total,rs,raw,x,z=combine(i)
            need(digitfield(y)[10032:]==raw[:10032])
            if i==0:need(samples[:2]==[(x,-1,raw[10032:20064]),(z,1,raw[20064:])])
        need(total['trips']==q['homes']-p['homes']+int(pose(q)==H)-int(pose(p)==H))
        need(sum(r['count']for r in rs)==total['transfers'])
        for r in rs:need(u<=r['first']<=r['last']<v)
        blocks.append(total);lengths.extend(rs)
    if not live:
        dump(P,'exchanges39',blocks);dump(P,'lengths39',lengths)
    result=[]
    for hand in ['L','R','both']:
        rows=[r for r in lengths if hand in (r['hand'],'both')]
        e=[r for r in rows if r['moves']==388]
        a=dict(hand=hand,transfers=sum(r['count']for r in rows),max_length=max(r['moves']for r in rows),
            count388=sum(r['count']for r in e),exact388=sum(r['eight']for r in e),
            earliest388=min(r['first']for r in e))
        result.append(a)
    print(len(blocks),sum(r['trips']for r in blocks),result[-1])
    if not live:dump(P,'transfer39',result)
if __name__=='__main__':main()
