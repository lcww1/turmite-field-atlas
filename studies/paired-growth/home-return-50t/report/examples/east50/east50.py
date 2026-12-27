"""Replay two natural doublets, check switching reads and archived calls."""
from pathlib import Path
import csv,gzip,hashlib,json,sys
base=Path(__file__).resolve().parent
H=(0,0,0);gate=(46,5,1);Z=(48,7,1);targets=(gate,Z)
cases=[
 (32,47312327742192,47312327742588,47312327743080,(42,6,2),47312327742356,47312327742784,3,(40,5,3),48,56),
 (37,47366127684416,47366127684780,47366127685112,(42,5,1),47366127684579,47366127684927,10,(41,4,3),56,60)]
def need(ok,*why):
    if not ok:raise ValueError(why)
def i(p):
    x,y,h=p;need(-55<=x<=76 and -76<=y<=75);return 132*(y+76)+x+55
def step(d,p,write=False):
    x,y,h=p;k=i(p);s=d[k];a=(h+(3 if s in range(1,5) else 1))%4
    if write:d[k]=(s+1)%10
    return x+(a==1)-(a==3),y+(a==0)-(a==2),a
def circuit(d,start=H):
    v=start;out=[]
    while True:
        out.append(v);v=step(d,v)
        if v==start:return out
        need(len(out)<80256)
def test(block,start,mid,stop,port,nine,opening,delay,cut,size,final):
    raw=(base/f'calls{block}.json').read_bytes()
    row=next(s for s in (base/'receipts.txt').read_text().splitlines()if int(s.split(',')[0])==47*10**12+(block-1)*10**10)
    begin,end,digest,stamp=row.split(',',3)
    need(int(begin)<start<stop<int(end) and digest==hashlib.sha256(raw).hexdigest())
    guess=next(r for r in json.loads(raw)['rows']if r['opening']==opening)
    need(guess['n']==size and guess['home']==mid and guess['pose']==list(port))
    need(guess['branch']['calls'][0]==['cut',delay,0,0,*cut,4])
    span=guess['span'];need(span['supported'] and len(span['breaks'])==1)
    need(span['breaks'][0][:3]==[0,delay,list(cut)])
    d=bytearray(gzip.decompress((base/f'home{block}.gz').read_bytes()))
    need(len(d)==20064 and max(d)<10 and len(circuit(d,Z))==size)
    live=False; p=H; readings=[];rows=[];log=[];homes=[];prefix=[];distances=None
    for t in range(start,stop):
        if p==H:homes.append(t)
        v=p;c=d[i(v)]
        if i(v)==i(port):readings.append((t,v,c))
        need(v not in targets)
        if max(abs(v[0]),v[1],-1-v[1])>=27:rows.append([t,*v,c,homes[-1]])
        if t==opening:
            detached=circuit(d,Z);need(len(detached)==size and gate in detached and H not in detached)
        p=step(d,v,True)
        if c in (0,4) or t==start:
            L=circuit(d)
            need((gate in L)==(Z in L))
            if live!=(Z in L):
                live=not live;log.append((t,v,c,live))
            if t==opening:
                distances=[L.index(q)for q in targets]
                prefix=L[:distances[1]]
                need(L.index(p)>distances[1] and L[span['breaks'][0][3]]==(*cut[:2],cut[2]^2))
                need(len(L)-L.index(p)==span['remaining'])
            if opening<=t<opening+delay:
                need(L[:L.index(Z)]==prefix and set(detached)<=set(L))
            if t==opening+delay:need(set(detached).isdisjoint(L))
    need(readings==[(nine,port,9),(opening,port,0)])
    need(homes==[start,mid]and p==H and len(circuit(d,Z))==final)
    need(log==[(opening,port,0,True),(opening+delay,cut,4,False)])
    print('Block',block,'read 9 at',nine,'and 0 at',opening,'gate and east distances',distances,
        'first cut after',delay,'at',cut,'loop',size,'to',final,'neither read')
    return rows
if __name__=='__main__':
    walk=[x for c in cases for x in test(*c)]
    with (base/'outer.csv').open()as f:
        rows=csv.reader(f);next(rows)
        need(walk==[list(map(int,r))for r in rows])
    print(len(walk),'outer departures agree with the physical ledger.')
