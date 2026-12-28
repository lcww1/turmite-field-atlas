"""Independent physical-board test of survival and motion. No predictor import."""
from cohort47 import *
from collections import defaultdict
from check47 import records,cuts,R,digitfield,rank
import time
def radi(L):return min(max(abs(x),y,~y)for x,y,h in L)
def trial(u,k,d,watched):
    p=H;b=bytearray(d);changes=set();active=[];steps=[];samples=[];route=[]
    markers={name:ring(d,z)for name,z in Q.items()} if watched else {}
    initial={n:q for n,q in markers.items()}
    old=ring(b)
    for t in range(u,u+40128):
        v=p;digit=b[idx(v)]
        if outer(v):route.append([t,*v,digit])
        p=step(b,v,True)
        if digit in (0,4):
            changes.add(v[:2]);new=ring(b)
            for ob in active:
                name,clock,q,z,size,pos,remaining,shared,delay,at,arrival,length=ob
                if not delay:
                    if z not in new:ob[8:10]=[t-clock,v]
                    else:check(new[:new.index(z)]==old[:old.index(z)],clock,t)
            if len(new)>len(old):
                i=new.index(v)+1;last=new.index(p)if p!=H else len(new)
                fresh=new[i:last]
                check(new[:i]+new[last:]==old and fresh and set(old).isdisjoint(fresh),u,t)
                jobs=[('band',fresh[(len(fresh)-1)//4])]if eligible(v)else []
                jobs.extend((name,z)for name,z in Q.items()if z in fresh)
                for n,z in jobs:
                    pos=new.index(z);prefix={a[:2] for a in new[:pos]}
                    shared=sum(a[:2]in prefix for a in new[last:])
                    active.append([n,t,v,z,len(fresh),pos,len(new)-last,shared,0,[],0,0])
            if markers:
                for n,c in list(markers.items()):
                    if v not in c and opposite(v) not in c:continue
                    nxt=ring(b,Q[n])
                    steps.append(dict(home=u,rank=k,target=n,clock=t,pose=v,read=digit,old=len(c),new=len(nxt),
                        before=radi(c),after=radi(nxt),was=int(H in c),now=int(H in nxt),change='merge'if len(nxt)>len(c)else 'split'))
                    markers[n]=nxt
            old=new
        if p==H:break
    else:raise RuntimeError(u)
    end=t+1
    for n,c in initial.items():
        j=markers[n]
        if H in c or any(v[:2]in changes for v in c):
            samples.append([n,len(c),radi(c),int(H in c),len(j),radi(j),int(H in j)])
    check(end==u+len(ring(d)))
    if active:
        for ob in active:
            ob[-1]=len(old)
            if ob[3]in old:ob[-2]=old.index(ob[3])
        w=b.copy();v=H;following=[];path=[]
        for j in range(40128):
            path.append(v)
            if outer(v):following.append([end+j,*v,w[idx(v)]])
            v=step(w,v,True)
            if v==H:break
        check(old==path and v==H)
    else:following=[]
    data=json.loads(json.dumps([u,end,active,samples])) if active or samples else None
    return data,steps,route,following
def five(name):
    f=Path("work/five47-run",str(name))
    blob=f.with_suffix('.bin').read_bytes();lines=f.with_suffix('.csv').read_text().splitlines()
    check(len(blob)==20064*len(lines))
    for i,line in enumerate(lines):
        u,v,m,k=map(int,line.split(','))
        yield u,k+1,blob[i*20064:(i+1)*20064]
def waitfor(f):
    while not f():
        if Path('work/flags/side-153').exists():raise SystemExit(153)
        time.sleep(4)
def frames(j,cap):
    waitfor(lambda:Path('work/span',str(cap)).is_file() and any(s.startswith(str(j)+' ') for s in Path('work/cohort.log').read_text().splitlines()))
    arr={u:(k,d,False)for u,k,d in iter_unpack('<QQ20064s',Path('work/span',str(cap)).read_bytes())}
    waitfor(lambda:Path('work/five47-run',str(min(B,cap+gap))+'.ok').is_file())
    for n in (cap,cap+gap):
        if n>B:continue
        for u,k,d in five(n):
            if not cap-gap<=u<cap:continue
            if u in arr:check(d==arr[u][1],u)
            arr[u]=(arr[u][0]if u in arr else k,d,True)
    return arr
def compare(j,cap,arr,checkpoint,receipt,archive=None):
    obs=[];motion=[];heads=[]
    for u in sorted(arr):
        k,d,watched=arr[u]
        if watched and archive is None:
            # Obtain the absolute trip number from the block starting home.
            for n in (cap,cap+gap):
                if n>B:continue
                file=Path('work/five47-run',str(n))
                row=next((q for q in file.with_suffix('.csv').read_text().splitlines()if int(q.split(',')[0])==u),None)
                if row:
                    before=next(q for q in records("report/raw/walk")if q['kind']in('I','C')and q['t']==n-gap)
                    k=rank(before)+int(row.split(',')[3])+1;break
        result,trace,outerVisits,nextTrip=trial(u,k,d,watched)
        motion.extend(trace)
        if archive is not None:
            check(archive.get(u,[])==outerVisits,u)
        if not result:continue
        end=result[1];obs.append(result)
        if result[2] and archive is not None:check(archive.get(end,[])==[v for v in nextTrip if v[0]<B],end)
        heads.append((u,k,bool(outerVisits)))
    raw=(P/'forecasts/growth'/f'{cap}.json').read_bytes()
    expected=json.loads(raw)
    start,stop,dig,stamp=receipt.split(',',3)
    check((int(start),int(stop))==(cap-gap,cap)and dig in(sha(raw),'missing'))
    t,f=cuts(R,checkpoint)
    check((expected['cap'],expected['home'],expected['board'],expected['rank'])==(cap,t,sha(digitfield(f)),rank(checkpoint)),cap,'boundary')
    truth=dict((u,(k,o))for u,k,o in heads)
    exact=int(obs==expected['events'])
    if not exact:
        if archive is None:Path('work/flags/discrepancy').touch()
        else:check(exact,'forecast differs',cap)
    answers=[];trans=[]
    for u,end,active,moves in obs:
        rank0,outer0=truth[u]
        for n,clock,q,z,size,pos,rem,shared,delay,at,arrival,length in active:
            answers.append(dict(block=j,home=u,trip=rank0,outer=int(outer0),close=end,who=n,opening=clock,pose=tuple(q),z=tuple(z),
                size=size,distance=pos,remaining=rem,shared=shared,delay=delay,cut=tuple(at)if at else '',
                state='cut'if not arrival else 'restored'if delay else 'intact',at_close=arrival,next_length=length,
                next_read=end+arrival if arrival and end+arrival<B else '',actual_outer=int(outer(z)),
                receipt=int(dig!='missing'),block_exact=exact))
        for n,size,rad,was,last,after,now in moves:
            trans.append(dict(block=j,home=u,trip=rank0,outer=int(outer0),close=end,who=n,initial=size,before=rad,
                         was=was,final=last,after=after,now=now,move=after-rad))
    return [dict(block=j,cap=cap,digest=dig,time=stamp.replace(',','.'),prior=int(dig!='missing'),exact=exact,openings=len(answers),transitions=len(trans)),answers,trans,motion]
def score(live):
    if not live:
        by=defaultdict(dict)
        for u,k,d in iter_unpack('<QQ20064s',decompress(STORE.read_bytes())):by[1+(u-A)//gap][u]=(k,d,False)
        for u,v,k,m,d in iter_unpack('<QQQI20064s',decompress((P/'witness/five60.gz').read_bytes())):
            j=1+(u-A)//gap
            if u in by[j]:check(by[j][u][:2]==(k,d))
            by[j][u]=(k,d,True)
        archive={u:[list(a)for a in lines] for u,lines in ledger(P/'raw/walk.outer')}
        report=[[],[],[],[]]
    cumulative=Counter()
    for j in range(1,501):
        cap=A+j*gap;loc=Path('work/actions',str(j)+'.json')
        if live and loc.is_file():results=json.loads(loc.read_bytes())
        else:
            arr=frames(j,cap)if live else by[j]
            point=next(q for q in records('report/raw/walk') if q['kind']=='C'and q['t']==cap)
            receipt=(P/'raw/block-receipts.csv').read_text().splitlines()[j-1]
            results=compare(j,cap,arr,point,receipt,None if live else archive)
            if live:
                temp=loc.with_suffix('.part');temp.write_text(json.dumps(results));temp.rename(loc)
                for b in results[1]:
                    if b['who']!='band'and b['state']!='cut':
                        with open('work/milestones','a')as h:print(b['who'],b['state'],b['opening'],b['next_read'],file=h)
            else:
                if loc.exists():check(json.loads(loc.read_bytes())==json.loads(json.dumps(results)),'online and closed',j)
                report[0].append(results[0])
                for r,v in zip(report[1:],results[1:]):r.extend(v)
        cumulative['errors']+=1-results[0]['exact']
        for b in results[1]:
            cumulative[b['state']if b['who']=='band'else 'other']+=1
        if live or j==500:print(j,dict(cumulative),flush=True)
    if not live:
        for key,a in zip(('receipts','survival','migration','switches'),report):
            if a:save(key,list(a[0]),a)
if __name__=='__main__':score('--live'in sys.argv)
