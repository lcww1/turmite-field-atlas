"""Exact Boolean dependence during the western trip under visited-only edits.
A gate controls the destination. Other sites decide whether home is attached.
"""
from west36 import *
from fractions import Fraction
from control36 import unpack,out
from observe import records
from itertools import product
from functools import reduce
from math import prod
from collections import Counter
cells=q.cells
def witness(d,z,y,free):
    # If separate, seek a path to y. If joined, seek a return avoiding y.
    # A shortest witness has no repeated pose except a closing return.
    # Distinct outgoing edges at a repeated cell force consistent choices.
    expected=y in q.loop(d,z)
    target=z if expected else y
    found={z:None};queue=[z]
    for p in queue:
        if expected and p==y:continue
        for alt in range(1+int(cells(p)in free)):
            u=q.goto(d,p,alt)
            if u==target:
                path=[cells(p)]if alt else []
                while p!=z:
                    p,x=found[p]
                    if x:path.append(cells(p))
                need(len(set(path))==len(path)>0 and set(path)<=free)
                need((y in q.loop(q.switch(d,path),z))!=expected)
                return path
            if u not in found:found[u]=(p,alt);queue.append(u)
    return None
def decide(d,free):
    w=witness(d,H,W,free)
    if not w:return int(W in q.loop(d,H))
    j=min(w,key=lambda j:(max(abs(q.loc(j)[0]-43),abs(q.loc(j)[1]+0.5)),j))
    f=free-{j}
    keep=decide(d,f);flip=decide(q.switch(d,[j]),f)
    return keep if keep==flip else (j,keep,flip)
def inputs(t):
    if isinstance(t,int):return set()
    return {t[0]}|inputs(t[1])|inputs(t[2])
def value(t,m):
    while not isinstance(t,int):t=t[1+int(t[0]in m)]
    return t
def examine(d,a,z,last):
    base=q.digits(q.loadInterval(35))
    pins=set(q.simple(a,q.loadInterval(35))['pins'])
    free,_,_=q.freedom(a,z)
    need(not pins&free and G<=free)
    need(all(last[j]<home and RIGHT[d[j]]==RIGHT[base[j]]for j in pins|G))
    # The short LL cut also excludes H. The RR western cut excludes H.
    need(H not in q.closed(base,C,set(range(q.SIZE))-pins-G))
    need(H not in q.closed(q.switch(base,G),W,set(range(q.SIZE))-pins-G))
    tr=d.copy();p=H;trees={};example={}
    for i in range(349):
        available={j for j in free-G if last[j]<home+i}
        need(all(tr[j]==z[j]%10 for j in available))
        t=decide(tr,available)
        if t!=0:
            trees[i]=t
            example[i]=witness(tr,H,W,available)
        if i==348:break
        j=cells(p);need(j not in available|G|pins)
        c=tr[j];tr[j]=(c+1)%10;p=step(p,c)
    need(p==H)
    # For each block of offsets, tabulate the complete function of the
    # sites left in its decision trees. Weights count starting digits.
    acts=[([162,163],'extra north'),([169,172,173],'north'),
          ([177,180,181],'south'),([187,188],'extra south')]
    need(set(trees)<={i for n,v in acts for i in n})
    groups=[];seen=set()
    for times,name in acts:
        t=[trees.get(i,0) for i in times]
        scope=sorted(set().union(*(inputs(n)for n in t)))
        need(not seen.intersection(scope) and len(scope)<18)
        seen.update(scope)
        odds=[]
        for k in scope:
            v,w=q.choices(a[k]%10,z[k]-a[k])
            odds.append([len(v)-len(w),len(w)])
        count=0;cases=0;support=set();bits=set()
        for m in range(1<<len(scope)):
            sw={x for j,x in enumerate(scope)if m>>j&1}
            ok=value(t[0],sw);need(all(value(l,sw)==ok for l in t))
            if ok:
                bits.add(m);cases+=1
                count+=prod(v[m>>j&1]for j,v in enumerate(odds))
        for j,k in enumerate(scope):
            if any((m^(1<<j))not in bits for m in bits):support.add(k)
        active=(0 in bits)
        different=[m for m in range(1<<len(scope)) if (m in bits)!=active]
        cheapest=min((sorted(q.loc(x)for j,x in enumerate(scope)if m>>j&1)for m in different),key=lambda v:(len(v),v),default=[])
        total=prod(sum(w)for w in odds)
        groups.append(dict(name=name,offsets=times,active=int(0 in bits),sites=list(map(q.loc,scope)),
                           weights=odds,essential=sorted(map(q.loc,support)),masks=sorted(bits),
                           successes=count,total=total,share=str(Fraction(count,total)),
                           cheapest=cheapest,example=[list(map(q.loc,example.get(i)or []))for i in times]))
    for j,k in [(1,q.ix(43,1)),(2,q.ix(43,-2))]:
        g=groups[j]
        need(g['sites']==[q.loc(k)]and g['masks']==[0]and g['share']=='1/2')
        need((a[k],z[k])==(116,121))
    need(all((a[k],z[k])==(39,41)for k in G))
    patterns=[]
    for bits in product(range(2),repeat=4):
        w=Fraction(1);seq=[]
        for r,bit in zip(groups,bits):
            u=Fraction(r['share']);w*=u if bit else 1-u
            if bit:seq+=r['offsets']
        if w:patterns.append(dict(bits=bits,states=seq,share=str(w)))
    need(sum(Fraction(v['share'])for v in patterns)==1)
    need(len(patterns)==2**sum(0<Fraction(v["share"])<1 for v in groups))
    # Each positive activation schedule has three target schedules, since
    # the two single gate flips have the same target set.
    schedules=sum(3 if v['states'] else 1 for v in patterns)
    need(schedules==3*len(patterns)-2 and any(not q["states"] for q in patterns))
    return dict(editable=len(free),fixed=349-len(trees),groups=groups,patterns=patterns,schedules=schedules)

def disclosure(full):
    early,late=[full[t]for t in sorted(full)]
    need(early['schedules']==46 and late['schedules']==10)
    masks=[set(r['masks']) for r in early['groups']]
    seen=set();mapping={}
    for j,r in enumerate(early['groups']):
        for k,x in enumerate(r['sites']):
            need(x not in mapping);mapping[x]=(j,k)
    clocks=[];removed=[]
    with open(P/'raw/walk.outer')as f:
        for r in csv.DictReader(f):
            t=int(r['t'])
            if t<35590000000000:continue
            z=int(r['x']),int(r['y'])
            if z in seen or z not in mapping:continue
            seen.add(z);j,k=mapping[z]
            # After the first further departure the turn at the earlier
            # trip is forced. Other sites retain their independent choices.
            before=len(masks[j])
            masks[j]={m for m in masks[j]if not(m>>k&1)}
            if before and not masks[j]:removed.append(t)
            clocks.append(dict(clock=t,position_changes_at=t+1,site=z,read=r['colour'],
                group=early['groups'][j]['name'],before=before,remaining=len(masks[j]),
                histories=3*2**sum(bool(v) for v in masks)-2))
    need(removed==[35883143262152,35883143262493])
    for j in (0,3):
        r=early['groups'][j];sites=r['sites']
        avail=[i for i,x in enumerate(sites)if x in seen]
        from itertools import combinations
        sufficient=lambda ids:all(any(m>>k&1 for k in ids)for m in r['masks'])
        need(not any(sufficient([i])for i in avail))
        unique,=[pair for pair in combinations(avail,2)if sufficient(pair)]
        g=sorted(sites[i]for i in unique)
        need(g==([(44,4),(45,5)]if j==0 else [(44,-5),(45,-6)]))
    write('disclosure36',clocks)
    print('Eliminated the extra windows at departures',removed)

def main(live):
    prefix='work/run/walk'if live else 'report/raw/walk'
    r=list(records(prefix))
    a=q.loadInterval(34)
    if live:d=bytearray(Path('work/scan/35590000000000.bin').read_bytes())
    else:d=bytearray.fromhex(json.loads((q.R/'west36.json').read_text())['digits'])
    need(hashlib.sha256(d).hexdigest()==forecast()[0]['before'])
    full={}
    for t in [35590000000000,36000000000000]:
        cnt=next((x for x in r if x['t']==t),None)
        if cnt is None and live:continue
        with cnt['src'].open('rb')as f:
            f.seek(cnt['off']);z,last=unpack(f.read(cnt['len']))
        m=examine(d,a,z,last)
        full[t]=m
        print(t,m['editable'],m['fixed'],len(m['patterns']),flush=True)
        for g in m['groups']:print(g['name'],len(g['essential']),g['share'],g['cheapest'])
    need(full[35590000000000]["schedules"]==46)
    if not live:
        disclosure(full)
        out('transfer36',full)
if __name__=='__main__':main('--live'in sys.argv)
