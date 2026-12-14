"""Verify continuity and separate the fixed prediction from what the ant did."""
import csv,hashlib,json,re,struct,sys,statistics
from pathlib import Path
from collections import Counter
root=Path(__file__).resolve().parents[1]
word='RLLLLRRRRR'
directions=[(0,1),(1,0),(0,-1),(-1,0)]
B=10**9;LIMIT=1000*B
def check(ok,why):
    if not ok:raise ValueError(why)
def sha(buf):return hashlib.sha256(buf).hexdigest()
def filehash(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def read(f):
    with f.open(newline='') as g:return list(csv.DictReader(g))
def rows(p):return [{k:int(v) for k,v in row.items()} for row in read(p)]
def output(p,data,keys=None):
    with p.open('x',newline='') as f:
        w=csv.DictWriter(f,fieldnames=keys or data[0].keys());w.writeheader();w.writerows(data)
def put(p,obj):
    with p.open('x') as f:json.dump(obj,f,sort_keys=True,indent=2);f.write('\n')
def xy(r):return (r['x'],r['y'])
def pose(r):return xy(r)+(r['heading'],)
def rect(r):return tuple(r[k] for k in ('west','east','south','north'))
def longest(b):return max(b[1]-b[0],b[3]-b[2])+1
def expand(b,p):
    w,e,s,n=b;x,y=p
    return min(w,x),max(e,x),min(s,y),max(n,y)
def load_bytes(folder,r):
    with (folder/'counts.bin').open('rb') as f:
        f.seek(r['offset']);b=f.read(r['bytes'])
    check(len(b)==r['bytes'],'short snapshot')
    return b
def sites(f):return {p for p,v in f.items() if v[0]}
def decode(r,raw):
    lo,hi,bt,tp=rect(r)
    check(-256<=lo<=r['x']<=hi<=255 and -256<=bt<=r['y']<=tp<=255,'bounds')
    check(r['bytes']==16*(hi-lo+1)*(tp-bt+1) and r['side']==longest(rect(r)),'side')
    check(0<=r['heading']<=3 and (r['heading']%2)==(r['t']%2)==(sum(xy(r))%2),'head parity')
    field={};width=hi-lo+1
    for j,(count,z) in enumerate(struct.iter_unpack('<QQ',raw)):
        if not count:check(z==0,'empty history');continue
        cell=(lo+j%width,bt+j//width)
        check(count<=z<=r['t'] and (z-1)%2==sum(cell)%2,'invalid departure clock')
        field[cell]=(count,z-1)
    check(sum(v[0] for v in field.values())==r['t'],'wrong total')
    seen=set(field)|{xy(r)}
    check(len(seen)==r['visited'],'history')
    xs,ys=zip(*seen)
    check((min(xs),max(xs),min(ys),max(ys))==rect(r),'history bounds')
    dx,dy=directions[r['heading']]
    check(field[(r['x']-dx,r['y']-dy)][1]==r['t']-1,'last move')
    return field
def continuity(a,f,b,g):
    check(a['t']<b['t'] and a['visited']<=b['visited'],'timeline')
    check((set(f)|{xy(a)})<=(set(g)|{xy(b)}),'lost visited cell')
    for pt,(n,last) in g.items():
        old,then=f.get(pt,(0,-1))
        check((n==old and last==then) or (n>old and last>=a['t']),'ledger reversal')
    check(g[xy(a)][0]>f.get(xy(a),(0,-1))[0],'no initial departure')
def turn(h,l):return (h+(1 if l=='R' else -1))%4
def go(x,y,h):
    dx,dy=directions[h];return x+dx,y+dy
def predicted(side,d=10):
    n=side//2;a=n-d;b=n-1
    turns='RRLL'*a+'RRRL'+'LRRL'*b+'LR'
    reads='0021'+'0011'*(a-1)+'0002'+'1001'*b+'10'
    x,y,h=2*d-n,n,0
    path=[];initial={}
    for t,c in zip(turns,reads,strict=True):
        check(word[int(c)]==t,'symbol->turn')
        path.append((x,y));initial.setdefault((x,y),int(c))
        h=turn(h,t);x,y=go(x,y,h)
    check((x,y,h)==(n+1,-n-1,2) and len(turns)==4*side-4*d-2,'symbolic endpoint')
    return turns,reads,initial
def ledger(tag,points,pre,f,a,g):
    # Each cell in points is counted once. A later revisit on the crossing
    # is not another site. Counters never wrap at a colour cycle.
    changes=[];total=0;different=0
    for x,y in sorted(points):
        old=f.get((x,y),(0,-1))[0]
        k,last=g.get((x,y),(0,-1))
        if k==old:continue
        check(k>old and pre['t']<=last<a['t'],'write history')
        total+=k-old;different+=old%10!=k%10
        changes.append(dict(side=a['side'],route=tag,x=x,y=y,count=k-old,last_departure=last,
                            before=old%10,after=k%10))
    changes.sort(key=lambda v:v['last_departure'])
    # With one departure per site the stored last-departure time is the only one.
    hit=total==len(changes)==different==2 and [w['last_departure'] for w in changes]==[pre['t'],a['t']-2]
    return dict(cells=len(points),writes=total,distinct_written=len(changes),changed=different,two_write=hit),changes
def observe(a,field,reads,b=None,expected=None):
    # Independent scalar simulation, checking the first expansion and the exact counters.
    g=field.copy();x,y,h=pose(a);box=rect(a);arrival=None;trace=[]
    for j,symbol in enumerate(reads):
        t=a['t']+j;pos=x,y;c=g.get(pos,(0,-1))[0]
        check(str(c%10)==symbol,('field read',t))
        l=word[c%10]
        trace.append((t,x,y,h,int(symbol),l))
        h=turn(h,l);g[pos]=(c+1,t)
        x,y=go(x,y,h);box=expand(box,(x,y))
        if arrival is None and longest(box)>a['side']:
            arrival=t+1
            check(b is not None and arrival==b['t'] and (x,y,h)==pose(b) and box==rect(b) and g==expected,('first exit',arrival))
    if b is not None and b['t']<=a['t']+len(reads):check(arrival==b['t'],'missed expansion')
    return trace
def mismatch(actual,expected):
    return next((i for i,(a,b) in enumerate(zip(actual,expected)) if a!=b),None)
def classify(s,ev,fields,reads,horizon):
    prev,pre,a=[ev[k] for k in [s-2,s-1,s]]
    b=ev.get(s+1);f=fields[s-1];g=fields[s];z=fields.get(s+1);n=s//2
    check(len(reads)==min(horizon-a['t'],8*s+64),'exposure')
    trace=observe(a,g,reads,b,z)
    fixed,cseq,initial=predicted(s)
    gap=b['t']-a['t'] if b else None
    enough=gap is not None or horizon-a['t']>=len(fixed)
    duration=gap if b else horizon-a['t']
    prefix=trace[:duration]
    ts=''.join(x[-1] for x in prefix);cs=reads[:duration]
    first_col=mismatch(cs,cseq);first_turn=mismatch(ts,fixed)
    enter=pose(a)==(20-n,n,0)
    corner=pose(pre)==(n,-n,2)
    shifted=pose(prev)==(a['x']+1,a['y']-1,a['heading'])
    time_ok=gap==len(fixed) if enough else None
    turns_ok=(gap==len(fixed) and ts==fixed) if enough or first_turn is not None else None
    colours_ok=(gap==len(fixed) and cs==cseq) if enough or first_col is not None else None
    landing=pose(b)==(n+1,-n-1,2) if b else None
    incorrect=[pt for pt,c in initial.items() if g.get(pt,(0,-1))[0]%10!=c]
    led,writes=ledger('predicted',initial,pre,f,a,g)
    shape=re.fullmatch(r'((?:RRLL)+)RRRL((?:LRRL)+)LR',ts) if gap and gap<=len(trace) else None
    ac=down=d=None;family=None
    if shape:
        ac,down=[len(k)//4 for k in shape.groups()];d=n-ac
        family=cs==('0021'+'0011'*(ac-1)+'0002'+'1001'*down+'10')
    actual={};same=None
    if b:
        # The difference of full counters identifies all actual departure
        # sites even if the next expansion lies beyond the sampled window.
        route={pt for pt,(k,_) in z.items() if k>g.get(pt,(0,-1))[0]}
        if duration<=len(trace):check(route=={(x,y) for _,x,y,*_ in prefix},'route support')
        actual,other=ledger('observed',route,pre,f,a,g)
        same=route==set(initial)
        if same:check(actual==led,'same route ledger')
        else:writes+=other
    tests=dict(corner=corner,entry=enter,shift=shifted,ready=not incorrect,timing=time_ok,turns=turns_ok,
               colours=colours_ok,landing=landing,two_write=led['two_write'])
    verdict='FAIL' if False in tests.values() else ('OPEN' if None in tests.values() else 'PASS')
    row=dict(side=s,previous=pre['t'],start=a['t'],end=b['t'] if b else None,
        wait=a['t']-pre['t'],gap=gap,predicted=len(fixed),x=a['x'],y=a['y'],heading=a['heading'],
        end_x=b['x'] if b else None,end_y=b['y'] if b else None,end_heading=b['heading'] if b else None,
        across=ac,down=down,inset=d,observed_colour_family=family,
        observed_cells=actual.get('cells'),observed_writes=actual.get('writes'),observed_two=actual.get('two_write'),
        route_same=same,predicted_cells=led['cells'],predicted_writes=led['writes'],predicted_distinct=led['distinct_written'],
        incorrect_first_colours=len(incorrect),first_colour_mismatch=first_col,first_turn_mismatch=first_turn,
        **tests,verdict=verdict,window_reads=len(reads),window_sha256=sha(reads.encode()))
    return row,writes,trace
def history(folder,input_dir):
    for name,h in {
        'events.csv':'5ee6b84e9bbd9a056cf4cbd0ec843738669ea54af01cf7b2df454067912dd307',
        'counts.bin':'c0c37930ab99ce125acfc53de673b89012bbf004346ba013951de710691c3d06',
        'samples.csv':'f86fe3b5cf356f36161fde889e0127262b395146fb368b0632eb30809fe03007',
        'reads.csv':'00df02dbd40b52b7fd635b20a01eb4f66b6e0fc2e9f5c6da9995d3f819df158f'}.items():
        check(filehash(input_dir/name)==h,'previous archive: '+name)
    erows=rows(input_dir/'events.csv')
    es={r['side']:r for r in erows if r['side']>=145}
    fields={s:decode(r,load_bytes(input_dir,r)) for s,r in es.items()}
    readings={int(r['side']):r['reads'] for r in read(input_dir/'reads.csv') if int(r['side'])>=147}
    past,_,_=classify(147,es,fields,readings[147],100*B)
    check(past['verdict']=='PASS' and past['gap']==546,'control at 147')
    previous=rows(input_dir/'samples.csv')[-1]
    prior=load_bytes(input_dir,previous)
    source=decode(previous,prior)
    continuity(es[148],fields[148],previous,source)
    chunks=sorted((folder/'chunks').glob('b[0-9][0-9][0-9][0-9]'))
    check(len(chunks)==90,"incomplete replay")
    checks=[]
    def checkstate(r,g):
        result=dict(clock=r['t'],side=r['side'],x=r['x'],y=r['y'],heading=r['heading'],
                    visited=r['visited'],nonzero=sum(k%10!=0 for k,_ in g.values()),
                    west=r['west'],east=r['east'],south=r['south'],north=r['north'],
                    since_last_expansion=r['t']-es[r['side']]['t'],forecast=None,required_cells=None,
                    correct_now=None,writes_so_far=None,touched_so_far=None,still_needed=None)
        if r['side']%2==0:
            s=r['side']+1
            pre=es[s-1];f=fields[s-1]
            path=predicted(s)[2]
            what,ws=ledger('predicted',path,pre,f,r,g)
            mismatch_sites=[(x,y,g.get((x,y),(0,-1))[0]%10,c) for (x,y),c in path.items() if g.get((x,y),(0,-1))[0]%10!=c]
            result.update(forecast=s,required_cells=len(path),correct_now=len(path)-len(mismatch_sites),
                          writes_so_far=what['writes'],touched_so_far=what['distinct_written'],still_needed=str(mismatch_sites[:8]))
        checks.append(result)
    checkstate(previous,source)
    for target,chunk in zip(range(110,1001,10),chunks,strict=True):
        check(int(chunk.name[1:])==target,"checkpoint order")
        snapshots=rows(chunk/'samples.csv')
        a,b=snapshots
        goal=int(chunk.name[1:])*B
        check(a==previous or {**previous,'offset':0}==a,'resume header')
        check(load_bytes(chunk,a)==prior,'resume bytes')
        check(a['offset']==0 and goal<=b['t']<=min(goal+100000,LIMIT),'grant')
        events=rows(chunk/'events.csv')
        check([r['side'] for r in events]==list(range(a['side']+1,b['side']+1)),'missing side')
        cursor=a['bytes']
        for r in events+[b]:
            check(r['offset']==cursor,'raw offset');cursor+=r['bytes']
            blob=load_bytes(chunk,r);g=decode(r,blob)
            if previous['t']==r['t']:
                check(r==b and pose(previous)==pose(b) and prior==blob,'repeated checkpoint')
            else:continuity(previous,source,r,g)
            if r is not b:
                check(xy(r) not in g and r['side']==previous['side']+1 and r['visited']>previous['visited'],'expansion')
                es[r['side']]=r;fields[r['side']]=g
            source=g;previous=r;prior=blob
        check(cursor==(chunk/'counts.bin').stat().st_size,'unused state bytes')
        checkstate(b,g)
        for a0 in read(chunk/'reads.csv'):
            s=int(a0['side'])
            check(s not in readings and es[s]['t']==int(a0['t']),'unknown window')
            readings[s]=a0['reads']
    check(set(readings)==set(range(147,max(es)+1,2)),'window set')
    return es,fields,readings,checks,source
def count_rows(ev,fields,reads,horizon):
    streak=[];writes=[];traces={}
    for s in range(149,max(ev)+1,2):
        row,ws,trace=classify(s,ev,fields,reads[s],horizon)
        streak.append(row);writes.extend(ws);traces[s]=trace
    return streak,writes,traces
