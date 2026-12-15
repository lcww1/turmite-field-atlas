#!/usr/bin/env python3
"""Standalone finite proof. Input is only the 132-site projection in entrance.json."""
from collections import Counter,defaultdict
from pathlib import Path
import csv,json,sys

def export(dest,file,rows):
    if dest is None:return
    with (Path(dest)/file).open('w',newline='')as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n')
        w.writeheader();w.writerows(rows)

def verify(path,dest=None):
    with open(path)as f:initial=json.load(f)
    word='LRRLRLLR';P=1580
    asof=initial['clock']
    assert asof==3623949267461 and initial['departed']==623385418
    board={(x,y):c for x,y,c in initial['cells']}
    assert len(board)==len(initial['cells'])==132
    assert all(1<=c<=8 for c in board.values())
    assert initial['head']==[1705,-13734,1]
    x,y,d=initial['head'];before=initial['departed']
    def step():
        nonlocal x,y,d,before
        c=board.get((x,y),0)
        old=c%len(word)
        state=(x,y,d,old)
        if not c:before+=1
        board[x,y]=1+old
        d=(d+{'L':3,'R':1}[word[old]])%4
        x+=(0,1,0,-1)[d];y+=(1,0,-1,0)[d]
        return state

    early=[step(),step()]
    assert before==initial['departed']
    full=asof+2
    start=board.copy()
    cycle=[step()for _ in range(P)]
    assert (x,y,d)==(cycle[0][0]+8,cycle[0][1]-8,cycle[0][2])
    # Verify the full tape entering all future translates of a generator site.
    # For a fixed height and residue, inspect consecutive sites to the final
    # potentially nonzero cell. Farther comparisons are zero on both sides.
    def key(a,b):return (a+b,a%8)
    orbit=defaultdict(list)
    m=Counter()
    for j,(a,b,h,c)in enumerate(cycle):
        orbit[key(a,b)].append((j,a//8));m[a,b]+=1
    assert len(orbit)==196
    checks=[];K=0;settle=0;first_new=set()
    for tag,events in sorted(orbit.items()):
        level,res=tag
        lo,hi=min(q for j,q in events),max(q for j,q in events)
        end=max([hi]+[a//8 for a,b in start if key(a,b)==tag])
        for q in range(lo,end+1):
            a=8*q+res;b=level-a;z=(a,b);nxt=(a+8,b-8)
            c=start.get(z,0)%8;other=board.get(nxt,0)%8
            assert c==other
            checks.append(dict(x=a,y=b,initial=c,translated_start=start.get(nxt,0)%8,translated_visits=m[nxt],translated_end=other))
        seq=sorted(events,key=lambda pair:pair[0]-P*pair[1])
        for i,(j,q)in enumerate(seq):
            assert cycle[j][3]==i%8
        K=max(K,len(seq))
        # For finite copy numbers reaching beyond the old seed and all class
        # spans, only the first chronological maximum-q phase is new in a class.
        settle=max(settle,1+end-lo)
        first_new.add(min(j for j,q in events if q==hi))
    assert len(first_new)==len(orbit)
    export(dest,'entrance-rays.csv',checks)
    print('Forward comparisons',len(checks),'site classes',len(orbit),'peak visits',K,'stable after',settle,'periods')

    # The preceding two comparisons fix the three onset clocks. At a full
    # event the heading and old label determine the turn and written symbol.
    trace=early+cycle
    for fields,name in [(2,'path'),(3,'pose'),(4,'full')]:
        mismatches=[]
        for i in range(2):
            a,b,h,c=early[i]
            if (a+8,b-8,h,c)[:fields]!=trace[i+P][:fields]:mismatches.append(i)
        observed=asof+max(mismatches)+1
        assert observed==initial['onsets'][name]
        print(name,observed)
    record=[]
    for j,(a,b,h,c)in enumerate(cycle):
        record.append(dict(phase=j,clock=full+j,x=a,y=b,incoming_heading=h,read=c,turn=word[c],write=(c+1)%8,outgoing_heading=cycle[(j+1)%P][2],first_on_stable_period=int(j in first_new)))
    export(dest,'cycle.csv',record)
    directions=bytes(r['outgoing_heading']for r in record)
    assert directions not in (directions*2)[1:-1]
    for j,r in enumerate(record):
        assert (r['outgoing_heading']-r['incoming_heading'])%4=={'L':3,'R':1}[r['turn']]
    print('Least positional period',P,'drift',8,-8,'turns',dict(Counter(r['turn']for r in record)))
    # Canonical unit edges by lower or western endpoint. A stabilising
    # translation of a finite-width strip must run along its axis.
    edges=Counter()
    for a in record:
        u,v,g=a['x'],a['y'],a['outgoing_heading']
        xx,yy=u+(0,1,0,-1)[g],v+(1,0,-1,0)[g]
        left,down=min(u,xx),min(v,yy)
        edges[left+down,left%8,'V'if u==xx else 'H']+=1
    for s in (1,2,4):assert any((level,(r+s)%8,kind)not in edges for level,r,kind in edges)
    assert len(edges)==351 and sum(edges.values())==P
    export(dest,'edges.csv',[dict(lower_sum=level,residue=r,orientation=kind,crossings=n)
                             for (level,r,kind),n in sorted(edges.items())])
    print('Drawing classes',len(edges),'least diagonal shift',8)
    # Verify the actual grouping of new positions with a second direct walk.
    x,y,d=initial['head'];board={(a,b):c for a,b,c in initial['cells']}
    before=initial['departed'];step();step()
    cumulative=[before];batches=[]
    for index in range(settle+2):
        fresh=set()
        for j,(a,b,h,c)in enumerate(cycle):
            if (x,y)not in board:fresh.add(j)
            assert step()==(a+8*index,b-8*index,h,c)
        assert fresh==first_new
        batches.append(len(fresh));cumulative.append(before)
    print('Per-period increments from full onset',batches)
    results=[]
    dates=(3623952824064,4000000000000,8000000000000)
    claims=(623826625,47272716825,543475248449)
    for target,claim in zip(dates,claims):
        n,j=divmod(target-full,P);a,b,h,c=cycle[j];assert n>=settle
        new=sum(i<=j for i in first_new)
        distinct=cumulative[settle]+(n-settle)*len(orbit)+new
        assert distinct==claim==initial['departed']+n*196+new
        # Check the final coordinate's first-visit contribution separately.
        row=dict(clock=target,cycles_from_full=n,phase=j,x=a+8*n,y=b-8*n,heading=h,read=c,old_departures=cumulative[settle],steady_cycles=n-settle,
                 distinct_per_cycle=len(orbit),final_inclusive_increment=new,fresh_head=int(j in first_new),distinct=distinct)
        results.append(row)
        print(target,'area',distinct,'head',row['x'],row['y'],h,'read',c,'fresh',row['fresh_head'])
    export(dest,'phase-counts.csv',results)
if __name__=='__main__':
    if not __debug__:raise RuntimeError('Enable assertions')
    verify(*sys.argv[1:])
