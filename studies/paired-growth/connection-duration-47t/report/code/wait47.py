"""When does a still-detached loop get the visits it needs?
Run from the directory containing report. See input/protocol.md for scope.
"""
import barrier47 as graph
from barrier47 import *
from bisect import bisect_left
from itertools import groupby
from check47 import records,cuts,R,digitfield
import price45
LIMIT=10**11
def gates(orbit):
    # Exactly one legal pose of the two at a boundary site is inside.
    inside=set(orbit)
    result={p[:2]:opposite(p)for p in orbit if opposite(p) not in inside}
    check(len(result)>0)
    return result
def approach(d,orbit):
    """Minimum visit price from home to each external heading, without
    visiting the target circuit. Also return the heading reached for free.
    Departures along the forbidden paid edges cannot enter this graph.
    """
    inside=set(map(key,orbit))
    check(key(H) not in inside)
    boundary=gates(orbit);targets={key(v)for v in boundary.values()}
    todo=[(0,key(H))];cost=[INF]*EXIT;cost[key(H)]=0
    adj=neighbors()
    while todo and targets:
        n,i=heappop(todo)
        if n!=cost[i]:continue
        targets.discard(i)
        c=d[i>>2];a,b=adj[i]
        if not 1<=c<=4:a,b=b,a
        check(a not in inside)
        if a!=EXIT and n<cost[a]:
            cost[a]=n;heappush(todo,(n,a))
        m=n+PRICE[c]
        if b!=EXIT and b not in inside and m<cost[b]:
            cost[b]=m;heappush(todo,(m,b))
    # A target not reachable from the exterior cannot win a finite-price race.
    result={v:cost[key(v)]for v in boundary.values()}
    check(min(result.values())<INF)
    return result
def mincost(approaches,d):
    return min(a+PRICE[d[idx(p)]]for p,a in approaches.items() if a<INF)
def capture(homes):
    """Rewind the independent counter walk to the preceding home."""
    w=Path('work/capture');pending=set(homes);found={}
    for b in sorted(w.glob('[0-9]*')):
        if not pending:break
        if not (b/'check').exists():continue
        with (b/'frames.bin').open('rb') as f,(b/'frames.csv').open() as inp:
            for row in csv.reader(inp):
                t,u,k,x,y,h,off=map(int,row)
                if u not in pending:continue
                f.seek(off);d=bytearray(f.read(20064))
                for _ in range(t-u):
                    x-=D[h][0];y-=D[h][1];j=idx((x,y,h));d[j]=c=(d[j]-1)%10
                    h=(h+(1 if 1<=c<=4 else -1))%4
                check((x,y,h)==H)
                found[u]=d;pending.remove(u)
    check(not pending,pending)
    return found
def arrivals(homes,physical,preview=False):
    dest=P/'witness/arrival47.gz'
    if preview or '--write'in sys.argv:
        found=capture(homes)
        if not preview:
            buf=b''.join(struct.pack('<Q20064s',t,found[t])for t in sorted(found))
            dest.write_bytes(gzip.compress(buf,mtime=0))
    else:found={t:bytearray(d)for t,d in iter_unpack('<Q20064s',decompress(dest.read_bytes()))}
    check(set(found)==homes)
    for u,d in found.items():
        path=ring(d);f=d.copy();v=H;items=[]
        for i,p in enumerate(path):
            check(v==p)
            if outer(p):items.append((u+i,*p,f[idx(p)]))
            v=step(f,v,True)
        check(v==H and items==physical[u],u)
    return found
def sampled(raw,stop):
    snapshots=[]
    for row in records(raw):
        if row['kind']!='C' or row['t']>stop:continue
        u,d=cuts(R,row);snapshots.append((u,row['t'],digitfield(d)))
    return snapshots
def touches(choices,source):
    """Complete enrolment. No sorting by outcome or by observed wait."""
    cells={p[:2]for e,g in choices.values()for p in e[4]}
    index=defaultdict(list)
    for u,items in source.items():
        for t,x,y,h,c in items:
            if (x,y)in cells:index[x,y].append((t,u,x,y,h,c))
    series={}
    for start,(e,g)in choices.items():
        row,_,_,old,orbit,f,end=e
        if not all(map(outer,orbit)):continue
        ports=gates(orbit);seen=Counter();path=[]
        arrivals=[]
        for cell in {p[:2]for p in orbit}:
            a=index[cell];j=bisect_left(a,(end,))
            # At most six visits at a single cell are possible before a switch.
            arrivals+=a[j:j+6]
        for t,u,x,y,h,c in sorted(arrivals):
            key=x,y;pose=x,y,h
            check(u>=end and ports[key]==pose)
            seed=f[idx(pose)]
            check((seed+seen[key])%10==c)
            seen[key]+=1
            path.append((t,u,pose,c,seen[key],PRICE[seed]))
            check((seen[key]==PRICE[seed])==(c in (0,4)))
            if c in (0,4):break
        series[start]=path
    return series
def iswin(p):return bool(p and p[-1][3]in (0,4))
def counts(initial,approaches,winner):
    q={p:PRICE[initial[idx(p)]]for p in approaches}
    candidates={p:approaches[p]+q[p]for p in q if approaches[p]<INF}
    answer={}
    for label,c in [('price',candidates),('quota',q)]:
        best=min(c.values());m=sum(a==best for a in c.values())
        answer.update({label+'_min':best,label+'_ties':m,label+'_rank':'',label+'_hit':''})
        if winner:
            check(winner in c)
            answer[label+'_rank']=1+sum(a<c[winner] for a in c.values())
            answer[label+'_hit']=int(c[winner]==best)
    return answer
def snapshots_for(start,orbit,f,snaps,path,end,won,ready):
    """Recompute prices with only the orbit digits restored. The paid
    edge of every exterior heading there enters the forbidden set. Its
    free edge stays the same until connection, so every approach price
    is unchanged by this restoration. Check this directly on all boards.
    """
    samples=[];last=path[-1][1] if won else None
    moves=[(t,p)for t,_,p,*_ in path]
    for u,clock,d in snaps:
        if u<=end or (won and u>=last):continue
        samples.append((u,clock,'grid',d))
    if won:samples.append((last,last,'winner',ready[last]))
    changed={idx(p)for p in orbit}
    for u,t,kind,d in samples:
        check(ring(d,orbit[0])==orbit)
        g=bytearray(d);prior=Counter(idx(z)for v,z in moves if v<u)
        for i in changed:
            check(d[i]==(f[i]+prior[i])%10)
            g[i]=f[i]
        a=approach(d,orbit)
        if prior:check(a==approach(g,orbit))
        price=mincost(a,d);restored=mincost(a,g)
        check(price<=restored)
        yield u,t,kind,a,price,restored,len(prior)
def trace(choices,physical,raw,stop=B,preview=False):
    paths=touches(choices,physical)
    winners={p[-1][1]for p in paths.values()if iswin(p)}
    boards=arrivals(winners,physical,preview)
    snaps=sampled(raw,stop)
    samples=[];results=[];reads=[];candidates=[];differences=[]
    for start,path in sorted(paths.items()):
        event,copy=choices[start]
        row,d,b,old,orbit,f,end=event
        win=iswin(path)
        route=approach(f,orbit)
        winner=path[-1][2]if win else None
        meta=counts(f,route,winner);p0=meta['price_min']
        check(price45.search(f,set(old),True)==p0)
        for z,ca in sorted(route.items()):
            candidates.append(dict(opening=start,pose=z,digit=f[idx(z)],quota=PRICE[f[idx(z)]],
                exterior=ca if ca!=INF else '',price=ca+PRICE[f[idx(z)]] if ca!=INF else '',
                won=int(z==winner)if win else ''))
        rec=dict(opening=start,home=row['home'],close=end,horizon=stop-end,size=len(orbit),
            sites=len(route),touched=len({q[2]for q in path}),reads=len(path),
            first=path[0][0]-end if path else '',joined=int(win),wait='',winning_home='',
            winner='',winning_digit='',winning_quota='',winning_approach='',winning_first='',
            prepared_after='',last_gap='',initial_offset='',final_offset='',unchanged_prefix='',closing_route_updates='',first_changed='',last_changed='',
            price_restored='',price_actual='',external='',local='',**meta)
        for t,u,v,c,j,k in path:
            reads.append(dict(opening=start,clock=t,home=u,pose=v,digit=c,
                ordinal=j,quota=k,remaining=k-j,winning_site=int(v==winner)if win else ''))
        for u,t,kind,a,price,restored,changed in snapshots_for(start,orbit,f,snaps,path,end,win,boards):
            samples.append(dict(opening=start,home=u,clock=t,stage=kind,touched=changed,
                close_price=p0,restored=restored,actual=price,external=restored-p0,local=price-restored,
                winning_approach=a[winner]if win else ''))
            if kind!='winner':continue
            w=winner;v0=idx(w);j=boards[u];tick=path[-1][0];paid=PRICE[f[v0]]
            turns=[q[0]for q in path if q[2]==w]
            last=turns[-2]+1 if len(turns)>1 else end
            # The winning approach is now free and the last visit costs one.
            check(len(turns)==paid and a[w]==0 and price==1 and j[v0] in (0,4))
            check(all(m< u for m in turns[:-1]))
            prefix=ring(j)[:tick-u];check(ring(j)[tick-u]==w)
            check(not set(prefix)&set(orbit))
            switches=[(i,p)for i,p in enumerate(prefix)if step(j,p)!=step(f,p)]
            for i,z in switches:
                differences.append(dict(opening=start,clock=tick,arrival_home=u,offset=i,
                    pose=z,before=f[idx(z)],now=j[idx(z)],distance=tick-u-i))
            # A free initial approach guarantees reachability on that board.
            # Its prefix need not survive until the successful trip.
            initial_route=ring(f)
            free=w in initial_route
            check(free==(route[w]==0))
            same=free and prefix==initial_route[:initial_route.index(w)]
            check((not switches)==same)
            rec.update(initial_offset=initial_route.index(w)if free else '',
                       final_offset=tick-u,unchanged_prefix=int(same))
            rec.update(wait=tick-end,winning_home=u,winner=w,winning_digit=f[v0],winning_quota=paid,
                winning_approach=route[w],winning_first=turns[0]-end,prepared_after=last-end,
                last_gap=tick-last,closing_route_updates=len(switches),
                first_changed=switches[0][1]if switches else '',
                last_changed=switches[-1][1]if switches else '',
                price_restored=restored,price_actual=price,external=restored-p0,local=price-restored)
            check(rec['last_gap']+rec['prepared_after']==rec['wait'])
        if win:check(rec['wait']==path[-1][0]-end)
        results.append(rec)
    return results,reads,samples,candidates,differences
def summaries(results):
    reached=[r for r in results if r['joined']]
    print('Tracked / touched / joined',len(results),sum(bool(r['reads'])for r in results),len(reached))
    print('Winning quota at close',Counter(r['winning_quota']for r in reached))
    print('Minimum price, quota hits',[(key,sum(r[key+'_hit']for r in reached),sum(r[key+'_hit']and r[key+'_ties']==1 for r in reached))for key in ('price','quota')])
    print('Exterior and local changes on winning trip',Counter((r['external']<0,r['local']<0)for r in reached))
    print('Winner approach at closure',Counter(r['winning_approach']for r in reached))
    print('Last gap takes over half',sum(2*r['last_gap']>r['wait']for r in reached),
        'of which already prepared',sum(r['winning_quota']==1 for r in reached))
    fixed=[r for r in results if r['horizon']>=LIMIT]
    landmark=[r for r in fixed if not r['joined'] or r['wait']>=gap]
    buckets=[]
    for stage,group in [('fixed',fixed),('after10',landmark)]:
        for k,label,cond in [('all','all',lambda r:True),('contact','early',lambda r:r['first']!='' and r['first']<gap),
                     ('contact','none',lambda r:r['first']=='' or r['first']>=gap),
                     ('price','1-5',lambda r:r['price_min']<=5),('price','6+',lambda r:r['price_min']>=6)]:
            if k=='contact' and stage!='after10':continue
            subset=[r for r in group if cond(r)]
            wins=[r for r in subset if r['joined'] and r['wait']<LIMIT]
            buckets.append(dict(stage=stage,measure=k,category=label,cases=len(subset),joined=len(wins)))
    print('Windows',[(r['stage'],r['category'],r['joined'],r['cases'])for r in buckets])
    return buckets
def main(choices):
    truth=dict(ledger(P/'raw/walk.outer'))
    groups=trace(choices,truth,'report/raw/walk')
    rows=groups[0];by={r['opening']:r for r in rows}
    for obs in parse(out/'followups47.csv'):
        if obs['tracked']!='1':continue
        r=by[int(obs['opening'])]
        check(str(r['wait'])==obs['wait']and (str(r['winner'])==obs['next_pose']))
    for name,data in zip(['waiting','touches','repriced','offers','changedRoute'],groups):
        if data:save(name,list(data[0]),data)
    summary=summaries(rows);save('horizons',list(summary[0]),summary)
def preview():
    end=int(Path('work/scorelive.log').read_text().splitlines()[-1].split()[1])
    frames=[r for f in sorted(Path('work/span').glob('[0-9]*'))if int(f.name)<=end for r in iter_unpack('<QQ20064s',f.read_bytes())]
    ab,ex=observations(frames)
    chosen={}
    for e in ex:
        rec,g=controls(e)
        if rec['status']=='kept':chosen[rec['opening']]=(e,g)
    rows=defaultdict(list)
    for b in sorted(Path('work/ordinal').glob('[0-9]*')):
        if int(b.name)>end:continue
        with (b/'events').open()as f:
            for row in csv.reader(f):
                t,x,y,h,c,m,u,k=map(int,row)
                rows[u].append((t,x,y,h,c))
    last=next(r for r in records('work/run/walk')if r['t']==end)
    close=cuts(R,last)[0]
    if close in rows:del rows[close]
    chosen={t:q for t,q in chosen.items()if q[0][-1]<=close}
    data=trace(chosen,rows,'work/run/walk',close,True)
    print('Preview through complete home',close,len(ab),len(ex))
    summaries(data[0])
    for row in data[0][:2]:print(row)
if __name__=='__main__':
    if '--preview'in sys.argv:preview()
    else:
        choices={}
        for e in observations(stored())[1]:
            rec,g=controls(e)
            if rec['status']=='kept':choices[rec['opening']]=(e,g)
        main(choices)

