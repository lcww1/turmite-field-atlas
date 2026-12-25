"""Check the shared tile hypothesis against the saved physical trips and raw reads."""
from check35 import P,N,Q,chain,data,need,read,iso,H,dump,sha
from links32 import initial,cycle,opposite
from named33 import extract
from circuit27 import selected
from pathlib import Path
import sys,csv,struct,json
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"examples"))
import tile35
C,W,M=(Q[k]for k in N)
def rings(d):return [cycle(d,q)for q in (C,W,M)]
def local(live):
    if not live:return extract(P/'data','current')[0]
    return list(selected())
def main(live):
    a=local(live)
    x=read('work/run/walk.links' if live else P/'raw/walk.links')
    calls=[r['call']for r in data('advance35.jsonl') if r['call']['type']=='event']
    need(len(calls)==3)
    home=[r['home']for r in calls]
    by={u:(v,k,f)for u,v,k,f in a}
    if live and home[-1] not in by:print('pending',home);return
    need(all(u in by for u in home))
    z=(45,1,2)
    print('Checked prediction clocks',home)
    transitions=[];frozen=[];facts=[]
    for u in home:
        v,mask,d=by[u];f=d.copy();walk=chain.home(f)
        need(len(walk)==v-u and [e[:3]for e in walk]==cycle(d,H))
        f=d.copy();status=rings(f)
        for j,(i,y,h,c) in enumerate(walk):
            p=(i,y,h);need(initial(f,p)==c)
            f[chain.ix(i,y)]=(c+1)%10
            if c not in (0,4) and p not in (C,W,M,z):continue
            b=rings(f)
            for n,q,old,new in zip(N,(C,W,M),status,b):
                opening=H not in old and H in new
                cut=H in old and H not in new
                if not (opening or cut or p==q):continue
                action='join' if opening else 'cut' if cut else 'read'
                event=dict(clock=u+j,home=u,offset=j,target=n,action=action,site=p,read=c,
                     before=len(old),after=len(new),distance=(-new.index(H))%len(new)if H in new else '')
                transitions.append(event)
                print(u+j,n,action,len(old),len(new),event['distance'])
            status=b
        frozen.append(status)
        facts.append((d,f,walk))
    d,e,tr=facts[0];d2,e2,tr2=facts[1];d3,e3,tr3=facts[2]
    before=rings(d);after=frozen[0]
    shared=lambda g:set(z[:2] for z in g[0])&set(z[:2] for z in g[1])
    need(list(map(len,before))==[4,828,4] and list(map(len,after))==[8,828,4])
    need(not shared(before) and shared(after)=={z[:2]} and z in after[0] and opposite(z) in after[1])
    need(before[1:]==after[1:] and after==rings(d2))
    need(tr[206]==(*z,9) and initial(e,z)==0)
    u0=home[0]+206
    j=next(j for j,r in enumerate(tr3)if r[:3]==z)
    u1=home[2]+j
    rows=[r for r in x if (r['x'],r['y'])==('45','1') and u0<=int(r['t'])<=u1]
    need([int(r['t']) for r in rows]==[u0,u1] and int(rows[-1]['previous'])==u0)
    need(initial(d2,z)==initial(d3,z)==0 and e2==d3)
    need(tr3[j]==(*z,0) and tr3[j+2]==(*C,6) and W not in [p[:3]for p in tr3])
    need(by[home[1]][0]==home[2])
    # The eight-pose circuit opens at (43,0,E). Check the maximal old subpath
    # reproduced by the next physical trip and the embedding of the western turn.
    seq=[p[:3]for p in tr3]
    k=seq.index(C)
    same=[i for i in range(-7,8) if seq[k+i]==after[0][i%8]]
    print('Matching offsets about centre',same,'overlap',shared(after),'zero persisted',u1-u0)
    print('Path around read',tr3[k-7:k+5])
    middle=[u for u,_,_,_ in a if home[0]<u<home[1]]
    need(not middle)
    # census selects every trip capable of toggling either detached circuit
    # independent of later survival. Absent toggles imply identical circuits.
    for i in range(8):
        p=after[0][i]
        facts_row=dict(index=i,pose=p,after_first=initial(e,p),before_second=initial(d2,p),
                      before_read_trip=initial(d3,p),in_western=int(opposite(p)in after[1]),
                      offset_from_read=seq.index(p)-k if p in seq else None)
        facts.append(facts_row)
    need(same==list(range(-6,2)))
    need(seq[k-6:k+2]==after[0][2:]+after[0][:2])
    need(all(r['site']!=M for r in transitions))
    # Verify the gap using the unmodified physical counts at every boundary.
    raw=Path('work/run/walk' if live else 'report/raw/walk')
    checkpoints=[r for r in read(raw.with_suffix('.csv'))if r['kind'] in ('I','C')]
    samples=[]
    with raw.with_suffix('.bin').open('rb') as buf:
        for r in checkpoints:
            buf.seek(int(r['off'])+tile35.K*16)
            count,last=struct.unpack('<QQ',buf.read(16))
            t=int(r['t'])
            need(count==39+int(t>u0)+int(t>u1))
            need(last==1+(u1 if t>u1 else u0 if t>u0 else 32738252715066))
            buf.seek(int(r['off'])+(tile35.K-3*132)*16)
            lower,prev=struct.unpack('<QQ',buf.read(16))
            need(count==lower and prev==1+(u1+7 if t>u1 else u0+167 if t>u0 else 32738252715865))
            samples.append(dict(clock=t,upper_departures=count,upper_last=last-1,lower_departures=lower,
                                lower_last=prev-1,original=count%10,control=(count-2)%10))
    notes=(P/'forecasts/bridge-stamp.txt').read_text().splitlines()
    need(notes[-1].split()[0]==sha((P/'notes/bridge-call.md').read_bytes()))
    need(int(notes[1].split(',')[1])<home[1] and int(notes[2].split(',')[1])<home[1])
    bundle=json.loads((P/'examples/tile35.json').read_text())
    need(all(by[v['home']][2]==bytes.fromhex(v['digits']) for v in bundle))
    checks=tile35.run()
    gates=[r for r in read(P/'raw/walk.focus') if r['tag']=='gate' and r['departure']=='1']
    need([(int(r['t']),int(r['x']),int(r['y']),int(r['read']),int(r['exit'])) for r in gates]==
         [(u0,45,1,9,0),(u0+167,45,-2,9,0),(u1,45,1,0,0),(u1+7,45,-2,0,0)])
    controls=[dict(upper=seed,lower=lo,offset=t,centre_joined=c,western_joined=w,together=g,
      centre_size=b,western_size=a)for seed,lo,events,last in checks for t,c,w,g,b,a in events+[(380,*last)]]
    if live:return
    need(len(checkpoints)==101 and samples[-1]['clock']==35*10**12)
    dump(P/'data','tile35',samples);dump(P/'data','control35',controls)
    dump(P/'data','links35',transitions)
    dump(P/'data','bridge35',facts[3:])
if __name__=='__main__':main('--live'in sys.argv)
