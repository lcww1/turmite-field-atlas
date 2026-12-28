"""Independent check of the exploratory panel. Use all physical outer reads.
--write exports the compact replay stream and verifies it against the live extraction.
--through N is for in-flight diagnostics only.
"""
from panel60 import select,folder,parse,P,save,ring,radi,idx,H,A,B,outer,cuts,R,rank,digitfield,records,check,step,opposite,gap
from collections import Counter,defaultdict
from pathlib import Path
from struct import iter_unpack
import gzip,json,csv,sys
def band(n):
    return 'outer' if n>=27 else 'middle' if n>=10 else 'inner'
def analyze(cap=500):
    live='--through'in sys.argv
    ext='--write'in sys.argv or live
    points=[r for r in records('report/raw/walk') if r['kind']in('I','C') and r['t']<=A+cap*gap]
    check(len(points)==cap+1)
    last=cuts(R,points[-1])[0]
    start,d0=cuts(R,points[0]);d=digitfield(d0)
    roster=select(d);check(roster==json.loads((P/'reference/roster60.json').read_text()))
    markers={int(i):tuple(q)for i,q in roster.items()}
    lookup={v:i for i,v in markers.items()}
    check(len(lookup)==len(roster) and all(outer(q)for q in markers.values()))
    init={i:ring(d,z)for i,z in markers.items()}
    loops=dict(init);seen=defaultdict(list);first={};summary=[];changes=[];history=[]
    source=P/'witness/panel60.gz'
    if ext:
        given=[json.loads((folder/f'{j}.json').read_bytes())for j in range(1,cap+1)]
        stream=b''.join(gzip.decompress((folder/f'{j}.gz').read_bytes())for j in range(1,cap+1))
        if not live:source.write_bytes(gzip.compress(stream,mtime=0,compresslevel=4))
    else:stream=gzip.decompress(source.read_bytes())
    frames=iter(iter_unpack('<QQ20064s',stream));nxt=next(frames,None)
    fset={t for t,_,_ in iter_unpack('<QQ20064s',stream)}
    outerLog=defaultdict(list)
    with (P/'raw/walk.outer').open()as f:
        next(f)
        for line in f:
            if not line.endswith('\n'):break
            t,x,y,h,c,prev,u=map(int,line.split(','))
            if t>=A+cap*gap:break
            if u in fset:outerLog[u].append((t,x,y,h,c))
            i=lookup.get((x,y,h))
            if i:first.setdefault(i,(u,t,c))
    lo=start;tick=rank(points[0]);count=0;coverage=[]
    for j,pt in enumerate(points[1:],1):
        hi,f=cuts(R,pt);end=digitfield(f)
        affected=set();actual=[]
        while nxt and nxt[0]<hi:
            u,k,d=nxt;nxt=next(frames,None)
            check(lo<=u and tick<k<=rank(pt))
            b=bytearray(d);path=ring(b);v=u+len(path);check(v<=hi)
            # All sites that switch on the literal home trip. Determine the
            # targets touched without using the collector's list of successes.
            moves=[];p=H;visits=[]
            for n,q in enumerate(path):
                check(p==q);c=b[idx(p)]
                if outer(p):visits.append((u+n,*p,c))
                if c in (0,4):moves.append(idx(p))
                p=step(b,q,True)
            check(p==H and visits==outerLog[u])
            sw=set(moves);touched=[i for i,L in loops.items() if any(idx(q)in sw for q in L)]
            check(touched)
            for i in touched:
                affected.add(i);z=markers[i];old=loops[i];q=old;entry=[]
                check(H not in q and q==ring(d,z))
                # Enumerate the newly frozen circuit on every switch, even
                # switches outside the circuit. Test the complete membership.
                a=bytearray(d)
                for n,p in enumerate(path):
                    c=a[idx(p)];step(a,p,True)
                    if c not in (0,4):continue
                    r=ring(a,z)
                    if q==r:continue
                    check(p in q or opposite(p)in q)
                    check(len(q)!=len(r))
                    entry.append([u+n,list(p),c,len(q),len(r),radi(q),radi(r),int(H in q),int(H in r)])
                    q=r
                check(entry and a==b and q==ring(b,z))
                ok=int(H in q);wins=[e for e in entry if not e[-2] and e[-1]]
                check(wins)
                off=ring(b).index(z)if ok else 0
                row=dict(id=i,target=list(z),home=u,trip=k,close=v,duration=v-u,inner=int(not visits),
                    start=len(old),finish=len(q),before=radi(old),after=radi(q),joins=len(wins),connected=ok,
                    win=wins[-1][0]if ok else '',offset=off,read=v+off if ok else '',changes=entry)
                actual.append(row)
                for t,pos,c,m,l,r0,r1,was,now in entry:
                    changes.append(dict(id=i,home=u,trip=k,clock=t,pose=tuple(pos),digit=c,before=r0,after=r1,
                        old=m,new=l,change='merge'if m<l else 'split',was=was,now=now))
                check(sum(e[4]-e[3]for e in entry)==len(q)-len(old))
                record={s:x for s,x in row.items() if s!='changes'}
                record.update(target=z,merges=sum(e[4]>e[3]for e in entry),splits=sum(e[4]<e[3]for e in entry),
                    low=min(e[5]for e in entry if not e[-2]),last_before=wins[-1][5])
                seen[i].append(record);history.append(record)
                if ok:
                    del loops[i]
                    if v+off<A+cap*gap:
                        # Every earlier clock, heading and colour was screened
                        # by a separate scan through the full physical ledger.
                        buf=bytearray(b);p=H
                        for n in range(off):p=step(buf,p,True)
                        check(p==z and first.get(i)==(v,v+off,buf[idx(z)]),i,first.get(i),row['read'])
                else:loops[i]=q
            tick=k;lo=v;count+=1
        if ext:
            ref=given[j-1]
            check(actual==ref['rows']and set(loops)==set(map(int,ref['remaining'])),j)
        check(all(L==ring(end,markers[i]) for i,L in loops.items()),j)
        coverage.append(dict(block=j,clock=pt['t'],stop=hi,changed=len(affected),remaining=len(loops)))
        tick=rank(pt);lo=hi
    check(nxt is None and len(fset)==count)
    for i,z in markers.items():
        rows=seen[i];win=i not in loops;lastrow=rows[-1] if win else {}
        if not win:check(i not in first or first[i][0]>=last,i)
        rr=[radi(init[i])]+[r['after']for r in rows if not r['connected']]
        s=dict(id=i,target=z,initial=rr[0],minimum=min(rr),before=rr[-1],final_band=band(rr[-1]),
            first_joins=sum(r['joins']for r in rows),affected=len(rows),wholly_inner=sum(r['inner']for r in rows),
            connected=int(win),trip=lastrow.get('trip',''),home=lastrow.get('home',''),close=lastrow.get('close',''),
            win=lastrow.get('win',''),last_before=lastrow.get('last_before',''),within=lastrow.get('low',''),
            duration=lastrow.get('duration',''),inner=lastrow.get('inner',''),delivery=lastrow.get('read',''),
            verified=int(win and i in first and first[i][1]==lastrow['read']),prior_inward=int(any(x>y for x,y in zip(rr,rr[1:]))),
            biggest_drop=max([0]+[x-y for x,y in zip(rr,rr[1:])]),four_move=sum(r['duration']==4 for r in rows))
        for bound in [27,10]:
            entries=[r for r in rows if not r['connected'] and r['before']>=bound>r['after']]
            name=str(bound)
            s['entries'+name]=len(entries)
            s['exits'+name]=sum(not r['connected']and r['before']<bound<=r['after']for r in rows)
            active=win and rr[-1]<bound
            s['wait'+name]=lastrow['close']-entries[-1]['close']if active else ''
            s['trips'+name]=lastrow['trip']-entries[-1]['trip']if active else ''
        summary.append(s)
    if not live:
        for n,data in [('panelTargets',summary),('panelTrips',history),('panelSwitches',changes),('panelBlocks',coverage)]:
            save(n,list(data[0]),data)
    winners=[r for r in summary if r['connected']]
    print(cap,'blocks |',len(summary),'poses |',count,'trips |',len(history),'changes by pose |',len(winners),'connected over',len(set(r['close']for r in winners)),'closing homes |',sum(r['verified']for r in winners),'read exactly')
    print('At start',Counter(r['final_band']for r in winners),'at winning write',Counter(band(r['last_before'])for r in winners),'all detached closures',Counter(band(r['minimum'])for r in winners))
    print('First trillion',Counter((r['final_band'],r['inner']) for r in winners if r['close']<=56*10**12),'later',Counter((r['final_band'],r['inner'])for r in winners if r['close']>56*10**12))
    print('No prior inward move',sum(not r['prior_inward']for r in winners),'4-move wins',sum(r['duration']==4 for r in winners),'inner winners',sum(r['inner']for r in winners))
    print('Distinct winning trips by duration',Counter(dict((r['close'],r['duration']) for r in winners).values()).most_common(6))
if __name__=='__main__':analyze(int(sys.argv[sys.argv.index('--through')+1])if '--through'in sys.argv else 500)
