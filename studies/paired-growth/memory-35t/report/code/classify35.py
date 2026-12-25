"""Aggregate block tables and replay representative square fields.
With --raw also validate each per-block sample against the census output."""
import sys,csv,hashlib
from collections import Counter
from pathlib import Path
from archive33 import rank
from observe import read,need
from race29 import dump
from history35 import run as history
from check import H,C,inspect,initial,turn,layouts,replay,predict,word,opposite,compress
from blank35 import catalogue
from check35 import N,Q
P=Path('report/data')
W=Path('work/square-census')
T=34*10**12
def save(path,data):
    if '--check' in sys.argv:need(path.read_bytes()==data,path)
    else:path.write_bytes(data)
def sample(d,g,target,s,clock,digits,edges):
    u,v=divmod(digits,10);q=Q[target]
    key,home,nodes,jmp=inspect(d,q)
    need(key==g and (u,v)==(initial(d,H),initial(d,home[1])) and turn(u)==s)
    arcs=compress(d,set(nodes[4:8]))
    need(sum(w for p,w in arcs.values())==edges)
    need((s,key[:4],u,v,clock//4%2) in catalogue())
    need(d[:10032]==b''.join(d[j:j+132] for j in range(19932,10031,-132)))
    return replay(d,q)
def run():
    dry='--live' in sys.argv
    raw=dry or '--check' not in sys.argv or '--raw' in sys.argv
    record=Path('work/run/walk.csv' if dry else 'report/raw/walk.csv')
    cuts=[r for r in read(record) if r['kind']in ('I','C')]
    tables=P/'blocks35'
    if not dry and '--check' not in sys.argv:tables.mkdir(exist_ok=True)
    good=layouts();signatures=catalogue()
    hrows=[];combined=Counter();triggers=Counter();phases=set()
    agg={};first={};samples={};sigs=Counter();witness=bytearray()
    last=None
    for a,b in zip(cuts,cuts[1:]):
        tag=b['t']
        if dry and not (W/(tag+'.out')).exists():break
        src=(W if raw else tables)/(tag+'.out')
        buf=src.read_bytes()
        if raw and not dry:save(tables/src.name,buf)
        header,*body=buf.decode().splitlines()
        start,end,total,n,runs,traced=map(int,header.split(','))
        need((last==start or start==T) and total==rank(b)-rank(a) and 0<runs<=n<=total)
        need(start<=int(a['t'])<end<=int(tag) and int(tag)-int(a['t'])==10**10)
        last=end
        hrows.append(dict(checkpoint=tag,begin=start,end=end,trips=total,fours=n,runs=runs,arcs_length=traced))
        counts=Counter();want={};pop=set()
        for line in body:
            bit,p,j,z,k,num,t=map(int,line.split(','))
            key=f'{p:04}{z}';name=N[j];s=2*bit-1;u,v=divmod(k,10)
            need(key in good and (j!=0 or key!='10321') and num>0 and start<=t<t+4<=end and t%4==0)
            sig=(s,key[:4],u,v,t//4%2);need(sig in signatures)
            phases.add(sig);sigs[s,key[:4],k]+=num
            typ=(name,s,key);idx=(name,s,key,k)
            need(idx not in pop);pop.add(idx)
            counts[name]+=num
            if typ not in want or want[typ][0]>t:want[typ]=(t,k)
            combined[typ]+=num
            if typ not in first or t<first[typ][0]:first[typ]=(t,k)
            if idx not in agg:agg[idx]=[0,t]
            agg[idx][0]+=num
            if z!=4:triggers[name,key,k]+=num
        need(counts==Counter({name:n for name in N}))
        if raw:
            data=(W/(tag+'.bin')).read_bytes()
            index=list(csv.reader((W/(tag+'.csv')).open()))
            need(len(data)==len(index)*20064)
            for h,row in enumerate(index):
                t,bit,p,j,z,k,e=map(int,row)
                key=f'{p:04}{z}';name=N[j];s=bit*2-1;typ=(name,s,key)
                need(want.pop(typ)==(t,k))
                d=data[h*20064:(h+1)*20064]
                sample(d,key,name,s,t,k,e)
                if typ not in samples:samples[typ]=(e,d)
            need(not want)
    print(len(hrows),'blocks',sum(r['trips'] for r in hrows),'trips',sum(r['fours']for r in hrows),
       'four-move trips',len(phases),'first witnessed signatures',len(sigs),'colour classes',len(first),'target layouts')
    print('On exterior',dict(triggers))
    if dry:return
    need(len(hrows)==100 and len(cuts)==101 and last==int(read(P/'current-blocks33.csv')[-1]['end']))
    recovered=history(True)
    ref=Counter((r['target'],r['layout'],10*r['u']+r['v']) for r in recovered if T<=r['home']<last)
    need(ref==triggers,'sparse/dense mismatch',ref,triggers)
    examples=[];meta=P/'samples35.csv';bins=P/'samples35.bin'
    if not raw:
        records=read(meta);buf=bins.read_bytes()
        need(len(buf)==len(records)*20064)
        for i,r in enumerate(records):
            typ=(r['target'],int(r['turn']),r['layout'])
            samples[typ]=int(r['edges']),buf[i*20064:(i+1)*20064]
    need(samples.keys()==first.keys())
    for typ,(t,k) in sorted(first.items()):
        e,d=samples[typ]
        name,s,key=typ
        _,m,w,lengths=sample(d,key,name,s,t,k,e)
        examples.append(dict(target=name,turn=s,layout=key,count=combined[typ],home=t,
             digits=f'{k:02}',edges=e,mask=m,attached=w,sha256=hashlib.sha256(d).hexdigest()))
        witness.extend(d)
    rows=[]
    for (name,s,key,k),(n,t) in sorted(agg.items()):
        u,v=divmod(k,10);mask=9*(u in (0,4))+6*(v in (0,4))
        rows.append(dict(target=name,turn=s,layout=key,digits=f'{k:02}',trips=n,first=t,mask=mask,
            attached=word(predict(key,mask))))
    dump(P,'samples35',examples);save(bins,witness)
    dump(P,'counts35',rows);dump(P,'totals35',hrows)
if __name__=='__main__':run()
