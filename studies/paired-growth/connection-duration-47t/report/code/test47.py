"""Test pre-opening calls against actual writes and orbit inventories."""
from cohort47 import *
from links32 import cycle as walk
from growth47 import classify
from collections import defaultdict

def inspect(t,raw,rank):
    """No forecast inputs. Compute the two-move outcome on the writing walk."""
    p=H;d=bytearray(raw);u=t;rows=[];selected=[]
    while True:
        c=d[idx(p)]
        if eligible(p)and c in (0,4):
            q=opposite(p);old=walk(d,q)
            if H not in old:
                b=d.copy();v=p;states=[];poses=[]
                for j in range(3):
                    check(v!=H)
                    poses.append(v)
                    v=step(b,v,True)
                    states.append(set(walk(b,H)))
                check(set(old)<=states[0])
                full=set(old)<=states[1] and not set(old)&states[2]
                detached=walk(b,q)
                together=H not in detached and set(old)<=set(detached)
                delta=len(detached)-len(old) if full and together else ''
                row=dict(home=t,opening=u,trip=rank,pose=p,digit=c,size=len(old),cut=poses[2],
                    complete=int(full),joint=int(full and together),added=delta)
                rows.append(row)
                if full:selected.append((row,d.copy(),b,old,detached))
        p=step(d,p,True);u+=1
        if p==H:break
        check(u-t<40128)
    return rows,selected,d,u

def formula_order(d,p):
    # Reconstruct the expected cyclic order from the old local graph.
    L=ring(d);q=opposite(p);Q=ring(d,q);i=L.index(p)
    y,z=L[i+1:i+3];j=L.index(opposite(z))
    J=ring(d,opposite(y)) if d[idx(y)]in(0,4)else []
    return [q,y]+J[1:]+J[:1]+[z]+L[j+1:i+1]+Q[1:]

def observations(source):
    rows=[];examples=[]
    for t,k,d in source:
        R,J,closed,end=inspect(t,d,k)
        rows+=R
        for row,pre,after,old,detached in J:
            examples.append((row,pre,after,old,detached,closed,end))
    return rows,examples
def stored():
    return iter_unpack('<QQ20064s',decompress(STORE.read_bytes()))
def receipts():
    f=P/'forecasts'
    sent=[s.split()for s in (f/'deposited.txt').read_text().splitlines()]
    records=(P/'raw/block-receipts.csv').read_text().splitlines()
    times=[];by={};allcalls=[]
    for i,(line,deposit)in enumerate(zip(records,sent,strict=True)):
        start,end,h,stamp=line.split(',',3)
        cap=A+(i+1)*gap
        path=f/'growth'/f'{cap}.json'
        data=path.read_bytes();v=json.loads(data)
        check(int(start)==cap-gap and int(end)==v['cap']==cap)
        check(deposit[:2]==[end,sha(data)] and h in (sha(data),'missing'))
        before=int(h!='missing')
        by[cap]=before
        times.append(dict(block=i+1,start=start,end=end,received=stamp.replace(',','.'),digest=h,
                          recorded=before,openings=len(v['rows']),positive=sum(r['delay']==2 for r in v['rows'])))
        check(all(cap-gap<=r['home']<cap for r in v['rows']))
        allcalls+=v['rows']
    check(len(times)==100)
    from check47 import records as readboards,cuts,R,digitfield,rank
    for r in readboards('report/raw/walk'):
        if r['kind']!='C':continue
        v=json.loads((f/'growth'/str(str(r['t'])+'.json')).read_bytes())
        u,b=cuts(R,r)
        check((v['home'],v['rank'],v['board'])==(u,rank(r),sha(digitfield(b))))
    save('receipts',list(times[0]),times)
    return by,allcalls

def score(jobs):
    actual,example=observations(stored())
    # Compare the raw writing replay to the independently recovered opening starts.
    check([(r['home'],r['opening'],r['pose'],r['size'])for r in actual]==
          [(r['home'],r['opening'],r['pose'],r['size'])for r in jobs])
    by,calls=receipts()
    check(len(calls)==len(actual))
    starts={r['opening']:(pre,new)for r,pre,_,_,new,_,_ in example}
    rows=[]
    for r,c in zip(actual,calls,strict=True):
        u=r['opening'];j=1+(r['home']-A)//gap
        check((r['home'],u,r['pose'],r['digit'],r['size'])==
              (c['home'],c['opening'],tuple(c['pose']),c['digit'],c['n']))
        observed=r['complete'];predicted=int(c['delay']==2)
        hit=predicted and observed
        exact=0;order=0
        if hit:
            orig,seq=starts[u]
            order=int(formula_order(orig,r['pose'])==seq)
            exact=int(c['gain']==r['added'] and len(seq)==c['new'])
        rows.append(dict(**r,block=j,prior=by[A+j*gap],predict=predicted,
            predicted_gain=c['gain']if predicted else '',distance=c['dist']if predicted else '',
            extra=c['extra']if predicted else '',square=c['square'],exact=exact,order=order))
    save('calls',list(rows[0]),rows)
    totals=[]
    for tag,batch in [('all',rows),('prior',[q for q in rows if q['prior']]),('late',[q for q in rows if not q['prior']])]:
        c=Counter((r['predict'],r['complete'])for r in batch)
        totals.append(dict(sample=tag,openings=len(batch),tp=c[1,1],fp=c[1,0],fn=c[0,1],tn=c[0,0],
            sizes=sum(r['exact']for r in batch),orders=sum(r['order']for r in batch),
            squares=sum(r['square']for r in batch),four=sum(r['added']==4 for r in batch),
            square_errors=sum((r['added']==4)!=bool(r['square'])for r in batch)))
    save('test',list(totals[0]),totals)
    print('Recorded blocks',sum(by.values()),totals[1])
    return example,rows
