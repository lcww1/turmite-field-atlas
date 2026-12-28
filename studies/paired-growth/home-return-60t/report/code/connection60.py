"""Summarise the prospective five markers, including unchanged, failed and right-censored targets."""
from score60 import *
import ast,importlib.util
def main():
    rows=parse(out/'migration60.csv')
    opens=parse(out/'survival60.csv')
    events=parse(out/'passage60.csv')
    changes=parse(out/'switches60.csv')
    points=[r for r in records('report/raw/walk')if r['kind']in('I','C')]
    lo,d=cuts(R,points[0]);hi,e=cuts(R,points[-1])
    initial=digitfield(d);last=digitfield(e)
    summary=[];entries=[];linked=defaultdict(list)
    for t,v,k,m,d in iter_unpack('<QQQI20064s',decompress((P/'witness/five60.gz').read_bytes())):
        f=bytearray(d)
        for p in ring(d):step(f,p,True)
        nxt=ring(f)
        for n,z in Q.items():
            if z in nxt:linked[n].append((v,v+nxt.index(z)))
    import datetime
    registered=[]
    for (cap,dig,ns),receipt in zip((a.split()for a in (P/'forecasts/deposited.txt').read_text().splitlines()),parse(out/'receipts60.csv'),strict=True):
        stamp=receipt['time'];sec,part=stamp.split('.')
        start=int(datetime.datetime.fromisoformat(sec+'+00:00').timestamp())*10**9+int(part.split('+')[0].ljust(9,'0'))
        check(receipt['cap']==cap and receipt['exact']=='1')
        registered.append(dict(cap=cap,deposited=ns,received=start,lead_ns=start-int(ns),
           ontime=int(start>int(ns)and dig==receipt['digest'] and receipt['prior']=='1')))
    save('lead',list(registered[0]),registered)
    print('Verified pre-block receipts',sum(q['ontime']for q in registered),'of',len(registered))
    check(all(q['ok']=='1' for q in parse(out/'static60.csv')),'wrong static delay')
    for n,z in Q.items():
        turns=[q for q in rows if q['who']==n];joins=[q for q in opens if q['who']==n]
        circuit=ring(initial,z);check(H not in circuit)
        current=radi(circuit);size=len(circuit);active=0
        minimum=current;prior=current;first=None;last_drop=None;first_r=None
        crossings={27:[],10:[]};recross={10:0,27:0}
        for m in turns:
            before,after,was,now,old,new,home,v,k=map(int,(m[x]for x in ['before','after','was','now','initial','final','home','close','trip']))
            check((current,size,active)==(before,old,was))
            t=[q for q in changes if q['target']==n and int(q['home'])==home]
            check(sum(int(q['new'])-int(q['old']) for q in t)==new-old)
            check(sum(int(q['now'])-int(q['was']) for q in t)==now-was)
            if not now:minimum=min(minimum,after)
            if not first and not now:
                if after<before:last_drop=m
                for c in [27,10]:
                    if before>=c>after:crossings[c].append((k,v))
                    elif before<c<=after:recross[c]+=1
                prior=min(prior,after)
            if now and not first:
                first=m;first_r=before
                for c in [27,10]:
                    band=before<c;when=crossings[c][-1]if band and crossings[c]else None
                    entries.append(dict(name=n,bound=c,crossings=len(crossings[c]),recrossings=recross[c],
                        last_in=when[1]if when else '',wait_moves=v-when[1]if when else '',
                        wait_trips=k-when[0]if when else '',skip=int(not band),arrival=v))
            current=after;size=new;active=now
        done=ring(last,z)
        check((current,size,active)==(radi(done),len(done),int(H in done)))
        read=[int(e['clock'])for e in events if e['name']==n and e['kind']=='read']
        arrivals=sorted({int(q['next_read']) for q in joins if q['next_read']})
        check([v for v in read if v<hi]==[v for _,v in linked[n] if v<hi],n)
        check(set(arrivals).issubset({v for _,v in linked[n]}),n)
        check(sum(q['kind']=='join'and q['name']==n for q in events)==len(joins))
        summary.append(dict(name=n,target=z,start=radi(circuit),initial=len(circuit),min_detached=minimum,prior_min=prior,
          affected=len(turns),inner=sum(q['outer']=='0'for q in turns),joins=len(joins),inner_joins=sum(q['outer']=='0' for q in joins),
          lost=sum(q['state']=='cut'for q in joins),restored=sum(q['state']=='restored'for q in joins),
          intact=sum(q['state']=='intact'for q in joins),closes=sum(int(q['now'])for q in turns),
          first=first['close']if first else '',first_radius=first_r if first else '',threshold_violation=int(first_r>9)if first else '',
          last_drop=last_drop['close']if last_drop else '',wait_after_drop=int(first['close'])-int(last_drop['close']) if first and last_drop else '',
          intervening_trips=int(first['trip'])-int(last_drop['trip'])-1 if first and last_drop else '',
          readings=len(read),first_read=min(read,default=''),tail=current,final=size,active=active))
    save('named',list(summary[0]),summary)
    if entries:save('approach',list(entries[0]),entries)
    print('Named poses',[(r['name'],r['joins'],r['readings'],r['first_radius'])for r in summary])
    print('Last complete home',hi,'skipped tail',B-hi)
if __name__=='__main__':main()
