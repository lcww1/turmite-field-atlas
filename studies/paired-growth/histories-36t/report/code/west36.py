"""Replay a predicted 348-move trip on four fields. The event clocks
record the departure which changes connectivity. Sample at departure+1.
"""
import csv,json,hashlib
from pathlib import Path
from control36 import q,load,write,check,P,need,loadInterval,U,L,G,C,W,RIGHT,step
from named33 import extract
import sys
H=(0,0,0)
F=P/'forecasts'
home=35581028190820
def forecast():
    rows=[json.loads(z) for z in (F/'advance36.jsonl').read_text().splitlines()]
    call=next(r['call']for r in rows if r['call']['type']=='event'and r['call']['home']==home)
    need(call['end']==home+348)
    rows=call['events']
    need([(x[0],x[2])for x in rows]==[('western','join'),('western','cut')]*4)
    windows=[(i[1],j[1])for i,j in zip(rows[::2],rows[1::2])]
    return call,windows
def test(d):
    call,windows=forecast()
    need(hashlib.sha256(d).hexdigest()==call['before'] and d[U]==d[L]==1)
    a,b=map(loadInterval,(34,35));base=q.digits(b)
    pins=set(q.simple(a,b)['pins'])
    need(all(RIGHT[d[j]]==RIGHT[base[j]]for j in pins))
    record=[];changes=[];reference=None;events=[]
    for mode in ('LL','LR','RL','RR'):
        f=d.copy()
        for k,ch in zip((U,L),mode):
            if ch=='R':f[k]=9
        trace=[];p=H;last=(False,False)
        for j in range(349):
            u=home+j
            active=any(first<u<=end for first,end in windows)
            c,w,h=(q.loop(f,x)for x in (C,W,H))
            hc=H in c;hw=H in w
            need((hc,hw)==(C in h,W in h) and (W in c)==(C in w))
            need((W in c)==(mode[0]!=mode[1])and (mode!='RR' or len(w)==828))
            need((hc,hw)==(active and mode!='LL',active and mode!='RR'),mode,j)
            if (hc,hw)!=last:
                last=hc,hw
                changes.append(dict(mode=mode,clock=u-1,offset=j-1,after_c=int(hc),after_w=int(hw),
                    from_home_c=h.index(C)if hc else '',from_home_w=h.index(W)if hw else '',
                    home_length=len(h),centre_length=len(c),western_length=len(w)))
            record.append(dict(mode=mode,pose_clock=u,offset=j,site=p,home_c=int(hc),home_w=int(hw),
                 shared=int(C in w),home_length=len(h),centre_length=len(c),western_length=len(w)))
            if j==348:break
            k=q.cells(p);need(k!=-1 and k not in pins|G and p not in (C,W,(48,10,0)))
            val=f[k]
            if mode=='LL'and any(u in pair for pair in windows):
                events.append(['western',u,'join' if any(x==u for x,y in windows)else 'cut',list(p),val])
            trace.append((*p,val))
            f[k]=(val+1)%10;p=step(p,val)
            need((p==H)==(j==347))
        if reference is None:
            need(events==call['events'] and hashlib.sha256(f).hexdigest()==call['after'])
            reference=trace
        need(trace==reference)
        subset=[v for v in record if v['mode']==mode]
        print(mode,'home with C, W, active fields',sum(r['home_c'] for r in subset),sum(r['home_w'] for r in subset),
            sum(r['home_c'] or r['home_w']for r in subset))
    need(len(changes)==32 and len(record)==1396)
    return record,changes
def run(live):
    receipt=(F/'controls.txt').read_text().splitlines()
    need(hashlib.sha256((P/'notes/west-prediction.md').read_bytes()).hexdigest()==receipt[1].split()[0])
    need(all(int(v.split(',')[1])<home for v in receipt[3:5]))
    if live:
        data=[]
        for p in Path('work/past33').glob('35*.ok'):
            blob=p.with_suffix('.bin').read_bytes()
            for j,v in enumerate(csv.reader(p.with_suffix('.csv').open())):
                data.append((int(v[0]),bytearray(blob[j*q.SIZE:(j+1)*q.SIZE])))
    else:
        data=[(u,d) for u,v,k,d in extract(P/'data','current')[0]]
        r=load(P/'raw/walk.links')
        need(not any(int(z['t'])<home+348 and int(z['x'])==45 and int(z['y'])in(1,-2)for z in r))
    v=next(d for t,d in data if t==home)
    record,changes=test(v)
    if not live:
        write('west36',record);write('changes36',changes)
        sample=q.R/'west36.json'
        data=(json.dumps(dict(home=home,digits=v.hex(),windows=forecast()[1]),separators=(',',':'))+'\n').encode()
        if check:need(sample.read_bytes()==data)
        else:sample.write_bytes(data)
    for row in changes[:2]:print(row)
if __name__=='__main__':run('--live'in sys.argv)
