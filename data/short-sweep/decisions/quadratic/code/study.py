"""Run in code/. Source family.py, graph.json and check_graph.py are unchanged."""
import csv, hashlib, json, sys, collections
from pathlib import Path
import family as f
assert __debug__
out=Path('../results')
seeds=Path('../samples')
def flatten(v):
    if type(v) is int:yield v
    else:
        for x in v:yield from flatten(x)
def xs(i):return [a for a,h,g in f.E[i][3]]
def tag(i):return tuple(tuple((g-h)%4 for x,h,g in f.E[r][3]) for r in i)
def verify(d):
    # All first middle choices, and labels unique after fixing the incoming state.
    for p in (0,1):
        assert len({tag(v) for g in d['left'][p] for v in g})==4
        assert all(len(v)==8+4*p for g in d['left'][p] for v in g)
    for name in ('advance','return'):
        for a in range(2):
            assert len({tag(v) for v in d[name][a]})==2
    first=set()
    for r in range(3):
        for a in range(2):
            options=[v for group in d['middle'][r][a] for v in group]
            assert len(set(map(tag,options)))==2*(2,5,10)[r]
            for path in options:first.add(path[0])
    with (out/'bridges.csv').open('w') as z:
        t=csv.writer(z,lineterminator='\n')
        t.writerow(['row','unshifted_positions','even_left','odd_left','first_1_index'])
        for i in sorted(first):
            c=xs(i)
            assert all(a<=-7 or a>=0 for a in c)
            n=[sum(a<=-7 and a%2==b for a in c) for b in [0,1]]
            assert n==[4,4] and 1 in c
            t.writerow([i,' '.join(map(str,c)),*n,c.index(1)])
    with (out/'widths.csv').open('w') as z:
        t=csv.writer(z,lineterminator='\n')
        t.writerow(['group','row','width'])
        for name in ('left','advance','middle','return','right'):
            ids=set(flatten(d[name]))
            w=max(max(xs(i))-min(xs(i)) for i in ids)
            assert w<=15
            print(name,len(ids),w)
            for i in sorted(ids):t.writerow([name,i,max(xs(i))-min(xs(i))])
    return first

def record(k,p,r,index,d,first,colourword='LLRLRRL',save=False):
    n=k if r==1 else 2*k+2+int(r==2)
    P,plan=f.compose(d,n,p,index,r==1)
    assert P==296+128*k+48*p+32*r
    height=8+4*p+2*k
    i,delta=plan[height]
    assert i in first and delta==3*k
    # witness() also checks every read by literal replay.
    seeded=f.witness((P,plan),colourword,2)
    x=y=0;h=2
    lines=collections.defaultdict(list)
    for t,c in enumerate(seeded['turns']):
        lines[x+y,x%2].append((x,t))
        h=(h+(1 if c=='R' else -1))%4
        x+=f.DX[h];y+=f.DY[h]
    assert (x,y,h)==(-2,2,2)
    lag=0
    witness=None
    alignment=sum(f.E[i][2] for i,_ in plan[:height])
    for lane,xs0 in lines.items():
        v=sorted(xs0)
        assert v[-1][0]-v[0][0]<=3*k+15
        for j,((x1,t1),(x2,t2)) in enumerate(zip(v,v[1:]),1):
            q=(x2-x1)//2
            dt=q*P+t2-t1
            assert dt>0 and j%len(colourword)==seeded['reads'][t2]
            if j%len(colourword):lag=max(lag,dt)
            if lane==(height,(alignment+1)%2) and j==4:
                assert x1<=alignment-7-3*k and x2==alignment+1
                assert seeded['turns'][t2]=='R' and seeded['reads'][t2]==4
                witness=(dt,t1,q*P+t2,x1,height-x1)
    assert witness and (3*k+6)*P<2*witness[0]<=2*lag<(3*k+17)*P
    if save:
        name=f'k{k}-p{p}-r{r}-i{index}-n{len(colourword)}'
        state=dict(format='turmite-golly-state-v1',rule=colourword,step=0,head=[0,0,0,1],cells=seeded['cells'])
        (seeds/(name+'.json')).write_text(json.dumps(state,separators=(',',':'))+'\n')
        (seeds/(name+'.tape')).write_text(seeded['turns']+'\n'+''.join(map(str,seeded['reads']))+'\n')
    return [k,p,r,index,colourword,P,i,lag,*witness,len(seeded['cells']),hashlib.sha256(seeded['turns'].encode()).hexdigest()]

if __name__=='__main__':
    d=f.templates();first=verify(d)
    with (out/'records.csv').open('w') as z:
        t=csv.writer(z,lineterminator='\n')
        t.writerow('k,p,r,index,word,period,bridge,D,witness_lag,last_departure,old_read,site_x_proof,site_y_proof,paint,order_at_ground'.split(','))
        for k in [0,1,2,3,4,5,8,16,32,64]:
            for p in (0,1):
                for r in range(3):
                    count=f.count(k,r)
                    assert count==(16,40,80)[r]*16**k
                    # Exhaust k=0,1 and take fixed independent ranks at larger k.
                    ids=range(count) if k<=1 else sorted({0,1,count//3,count//2,count-2,count-1})
                    for i in ids:
                        save=k in [0,4,16] and not p and r==0 and i==0
                        t.writerow(record(k,p,r,i,d,first,save=save))
                        if save:t.writerow(record(k,p,r,i,d,first,'LLRLRRLL',True))
    print('bridge cases',len(first))
