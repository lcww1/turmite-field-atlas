"""Evaluate all five poses across complete blocks, including inner-only trips.
No call transcript is used when selecting the physical boards.
"""
from cohort47 import *
from check47 import records,cuts,R,digitfield,rank

def dataset(folder,raw,stop):
    checkpoints=[r for r in records(raw) if r['kind']in ('I','C') and r['t']<=stop]
    manifest=[];picked=[]
    for a,b in zip(checkpoints,checkpoints[1:]):
        p=folder/str(b['t'])
        digest=list(map(int,p.with_suffix('.ok').read_text().strip().split(',')))
        x,d=cuts(R,a);y,e=cuts(R,b)
        check((x,y)==tuple(digest[:2]) and len(digest)==28)
        if digest[-1]:check(int(p.with_suffix('.ranks').read_text())==rank(b)-rank(a))
        rows=list(csv.reader(p.with_suffix('.csv').open()))
        buf=p.with_suffix('.bin').read_bytes()
        check(len(buf)==len(rows)*20064)
        manifest.append(dict(block=b['t'],lo=x,hi=y,mask=digest[-1],trips=len(rows),summary=' '.join(map(str,digest[2:-1]))))
        for i,item in enumerate(rows):
            u,v,m,k=map(int,item)
            picked.append((u,v,rank(a)+k+1,m,buf[i*20064:(i+1)*20064]))
    check(len(manifest)==(stop-A)//gap)
    return manifest,picked

def assess(truth,raw,manifest,frames):
    cases=iter(frames);events=[];details=[];trace=[];markers=[]
    checkpoints=[r for r in records(raw) if r['kind']in ('I','C')]
    focus=Q['east']
    for a,b,item in zip(checkpoints,checkpoints[1:],manifest):
        start,initial=cuts(R,a);stop,final=cuts(R,b)
        current=digitfield(initial)
        check((item['block'],item['lo'],item['hi'])==(b['t'],start,stop))
        old=[ring(current,q)for q in Q.values()]
        # Independently check the whole-block negative screen from visit counts.
        mask=0;summary=[]
        def depth(p):return max(abs(p[0]),p[1],-1-p[1])
        for i,(q,c)in enumerate(zip(Q.values(),old)):
            exposure=changes=0
            for pos in {v[:2]for v in c}:
                delta=final[pos]-initial[pos];check(delta>=0);exposure+=delta
                for flip in (0,4):
                    first=(flip-initial[pos])%10
                    if delta>first:changes+=1+(delta-1-first)//10
            n=final[q[:2]]-initial[q[:2]]
            if changes or n or H in c:mask|=1<<i
            summary.extend([len(c),min(map(depth,c)),exposure,changes,n])
        check(mask==item['mask'] and item['summary']==' '.join(map(str,summary)))
        end=start;prior_rank=rank(a)
        for j in range(item['trips']):
            u,v,k,bits,d=next(cases)
            check(start<=end<=u<v<=stop and prior_rank<k<=rank(b))
            if end==u:check(current==d and k==prior_rank+1)
            if any(H in c for c in old):check(end==u)
            check(old==[ring(d,q)for q in Q.values()])
            active={name for name,c in zip(Q,old)if H in c}
            rows,ev,after=true_events(d,u,k,active)
            check(ev['end']==v and truth.get(u,[])==rows)
            path=ring(d);check(len(path)==v-u)
            if ev['events']:events.append(ev)
            new=[ring(after,q)for q in Q.values()]
            z=old[3];f=new[3]
            seq=[r for r in ev['events']if r[0]=='east']
            details.append(dict(home=u,end=v,trip=k,mask=bits,outer_reads=len(rows),
                east_before=len(z),east_after=len(f),radius_before=min(map(depth,z)),radius_after=min(map(depth,f)),
                joins=sum(r[2]=='join'for r in seq),cuts=sum(r[2]=='cut'for r in seq),
                reads=sum(r[2]=='read'for r in seq),linked_at_close=int(H in f)))
            if seq:
                trace.extend(dict(home=u,trip=k,t=t,event=tag,pose=tuple(p),digit=n,
                    linked_at_close=int(H in f),radius_after=min(map(depth,f)))for name,t,tag,p,n in seq)
            current=after;prior_rank=k;end=v;old=new
        check(old==[ring(digitfield(final),q)for q in Q.values()])
        if end==stop:check(current==digitfield(final))
        if any(H in c for c in old):check(end==stop)
    check(next(cases,None)is None)
    print('Five-pose scan',len(details),'physical candidates,',len(events),'event trips,',
          sum(not r['outer_reads']for r in details),'candidate trips wholly inside')
    print('East',Counter(r['event']for r in trace),[r['t']for r in trace if r['event']=='read'])
    return events,details,trace
def checked(truth):
    loc=P/'witness/five47.gz'
    if '--write'in sys.argv or '--five'in sys.argv:
        m,c=dataset(Path('work/five47-run'),'report/raw/walk',B)
        data=b''.join(struct.pack('<QQQI20064s',*z)for z in c)
        if '--write'in sys.argv:loc.write_bytes(gzip.compress(data,mtime=0))
        check(decompress(loc.read_bytes())==data)
        save('fiveBlocks',list(m[0]),m)
    blocks=[{k:int(v)if k!='summary'else v for k,v in r.items()}for r in parse(out/'fiveBlocks47.csv')]
    check(len(blocks)==100)
    frames=iter_unpack('<QQQI20064s',decompress(loc.read_bytes()))
    frames=list(frames)
    events,detail,trace=assess(truth,'report/raw/walk',blocks,frames)
    for n,t in [('fiveTrips',detail),('eastern',trace)]:
        if t:save(n,list(t[0]),t)
    return events
