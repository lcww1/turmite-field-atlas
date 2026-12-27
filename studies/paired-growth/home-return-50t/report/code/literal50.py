"""Writing replay from the second full physical ledger. No forecast helpers."""
from cohort47 import *
from collections import defaultdict
from profile47 import observe
import time
def literal(field,t,p,circuit,loop,arm):
    b=bytearray(field)
    suffix=circuit[circuit.index(p)+1:]
    z=loop[(len(loop)-1)//4]
    if arm:
        keys=[]
        for v in suffix:
            j=idx(v)
            if j!=idx(p) and j not in keys:keys.append(j)
            if len(keys)==16:break
        shift=hashlib.sha256(f'50T/{t}/{arm}'.encode('ascii')).digest()
        for j,s in zip(keys,shift):
            b[j]=([1,2,3,4]if b[j]in(1,2,3,4)else [5,6,7,8,9,0])[s%(4 if b[j]in(1,2,3,4)else 6)]
    cur=step(b,p,True)
    linked=ring(b);cut=linked.index(z)
    prefix=linked[:cut];check(linked[linked.index(cur):]==suffix)
    changed={idx(p)}
    later=div=changes=0;delta=0;active=set(changed);future=-1
    for n in range(1,4097):
        if cur==H:result=['home',n,div,later];break
        if cur==z:result=['arrival',n,div,later];break
        if max(map(abs,cur[:2]))>90:result=['outside',n,div,later];break
        if not(-55<=cur[0]<=76 and -76<=cur[1]<=75):raise ValueError(('outside rectangle',t,arm,cur))
        if not div and (n>len(suffix)or cur!=suffix[n-1]):div=n
        j=idx(cur);c=b[j]
        if j in changed and not later:later=n
        v=cur;cur=step(b,v,True)
        if c in (0,4):
            after=ring(b);changes+=1
            if z not in after or after[:after.index(z)]!=prefix:
                if z not in after:action='cut'
                else:
                    delta=after.index(z)-cut;check(delta)
                    action='insert'if delta>0 else'shorten'
                if not div:future=sum(idx(a)in active for a in suffix[n:])
                result=[action,n,div,later,*v,c]
                break
            changed.add(j);active.symmetric_difference_update([j])
    else:result=['limit',4096,div,later]
    return z,result,delta,changes,future
def trials(t,d):
    b=bytearray(d);v=H
    for k in range(40128):
        if eligible(v) and b[idx(v)]in (0,4):
            Q=ring(b,opposite(v))
            if H not in Q:
                order=Q[1:]+Q[:1];L=ring(b)
                yield t+k,v,[literal(b,t+k,v,L,order,arm)for arm in range(9)]
        v=step(b,v,True)
        if v==H:break
def compute(j,boards,rx):
    # Complete all comparisons on measured starting fields before reading calls.
    complete=[row for t,k,d in boards for row in trials(t,d)]
    profiles=[r for t,k,d in boards for r in observe(t,d)]
    cap=A+j*gap;raw=(P/f'forecasts/growth/{cap}.json').read_bytes()
    start,end,h,when=rx.split(',',3)
    check((int(start),int(end))==(cap-gap,cap) and h in (sha(raw),'missing'))
    pred=json.loads(raw);check(pred['cap']==cap)
    for record,observed,expected in zip(complete,profiles,pred['rows'],strict=True):
        clock,v,batch=record;b=expected['branch'];span=expected['span']
        check((clock,list(v))==(expected['opening'],expected['pose'])==(observed['opening'],observed['pose']))
        good=int(bool(span['supported'])and span['breaks']==observed['breaks']and span['remaining']==observed['remaining'])
        for a,((z,test,delta,n,future),call)in enumerate(zip(batch,b['calls'],strict=True)):
            check(list(z)==b['z'])
            yield dict(block=j,opening=clock,pose=v,arm=a,target=z,prior=int(h!='missing'),action=test[0],
               delay=test[1],diverge=test[2],revisit=test[3],change=tuple(test[4:7]),read=test[7]if len(test)>4 else '',
               predicted=call[0],exact=int(test==call),profile=good,positions=expected['n'],delta=delta,changes=n,
               future=future)
def main(live):
    counts=[Counter(),Counter()];wrong=bad=tot=positions=verified=0
    outputs=[]
    if not live:
        groups=defaultdict(list)
        for r in iter_unpack('<QQ20064s',decompress(STORE.read_bytes())):groups[1+(r[0]-A)//gap].append(r)
    for j in range(1,301):
        f=Path('work/span',str(A+j*gap))
        if live:
            while True:
                if Path('work/flags/side-153').exists():return
                if f.exists()and any(s.startswith(str(j)+' ') for s in Path('work/cohort.log').read_text().splitlines()):break
                if Path('work/core-done').exists()and f.exists():break
                time.sleep(4)
        boards=list(iter_unpack('<QQ20064s',f.read_bytes()))if live else groups[j]
        receipt=(P/'raw/block-receipts.csv').read_text().splitlines()[j-1]
        rows=list(compute(j,boards,receipt))
        verified+=int(receipt.split(',')[2]!='missing')
        for q in rows:
            counts[int(q['arm']>0)][q['action']]+=1
            if q['arm']==0:
                tot+=1;positions+=q['positions'];bad+=1-q['profile']
            wrong+=1-q['exact']
        if live:
            path=Path('work/actions',str(j)+'.json');path.parent.mkdir(exist_ok=True)
            path.write_text(json.dumps(rows))
            if wrong+bad:Path('work/flags/unmatched').touch()
        else:outputs.extend(rows)
        if live or j==300:
            print(j,verified,tot,positions,'errors',bad,wrong,'natural',counts[0]['insert'],'edited',counts[1]['insert'],counts[1]['shorten'],flush=True)
    if not live:
        print(counts)
        save('actions',list(outputs[0]),outputs)
if __name__=='__main__':main('--live'in sys.argv)
