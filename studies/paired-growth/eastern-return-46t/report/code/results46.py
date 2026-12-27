"""Reproduce the new results from the parent of report/."""
from cohort46 import *
from corner44 import square
from datetime import datetime,timezone
F=P/'forecasts'
def load(f):
    return [json.loads(v)for v in (F/f).read_text().splitlines()]
def timing(truth):
    from check46 import records,cuts,R,digitfield,rank
    a=load('connection46.jsonl');s=load('connection-samples.jsonl')
    calls=[r['call']for r in a]
    blocks=[c for c in calls if c['type']=='block']
    events=[c for c in calls if c['type']=='event']
    check(events==truth and len(blocks)==100)
    receipts={int(z.split(',')[1]):z.split()[0] for z in (F/'mirror.txt').read_text().splitlines() if ' C,' in z}
    at={r['t']:r for r in records('report/raw/walk')if r['kind']=='C'}
    for i,c in enumerate(blocks):
        t=A+(i+1)*gap;r=at[t]
        u,b=cuts(R,r)
        check((t,u,rank(r),sha(digitfield(b)))==(c['checkpoint'],c['home'],c['rank'],c['board']))
    for stem in ('connection','advance','reads'):
        before=(F/(stem+'46.jsonl.prior')).read_bytes()
        check(before.endswith(b'\n') and (F/(stem+'46.jsonl')).read_bytes().startswith(before)
            and sha(before) in (F/'prestart.txt').read_text())
    rows=[];parseTime=datetime.fromisoformat
    for j,(rec,samp)in enumerate(zip(a,s,strict=True)):
        c=rec['call'];u=c['home'];k=c['type']
        t=c['checkpoint']if k=='block' else c['events'][0][1]
        b=t if k=='block' else A+(1+(t-A)//gap)*gap
        check(j==samp['index'] and parseTime(rec['at'])<=parseTime(samp['requested'])<=parseTime(samp['received']))
        check(b in receipts)
        when=receipts[b]
        if k=='event':
            f=F/f'received-{t}.txt'
            if '--write'in sys.argv:
                stamps=list(Path('work/flags').glob('link-*-'+str(t)))
                if stamps:
                    check(len(stamps)==1)
                    f.write_text(datetime.fromtimestamp(stamps[0].stat().st_mtime,timezone.utc).isoformat(timespec='milliseconds')+'\n')
            if f.exists():when=f.read_text().strip()
        rows.append(dict(index=j,kind=k,clock=t,call=rec['at'],receipt=when,checkpoint=samp['checkpoint'],
            last_link=samp['link'],lead=round((parseTime(when)-parseTime(rec['at'])).total_seconds(),3),
            ahead=int(max(samp['link'],samp['checkpoint'])<t and parseTime(when)>parseTime(rec['at']))))
    save('connectionTiming',list(rows[0]),rows)
    print('Matched five-pose calls',len(rows),'ahead',sum(r['ahead']for r in rows))

import test46,barrier46,repeat46
from guards import build
from observe import records
from axis import cuts,R
from walk21 import digitfield
from paths31 import chains
from plan30 import cost
from discount import improve

def eastern():
    q=list(records("report/raw/walk"))[-1];check(q['t']==B)
    t,f=cuts(R,q);d=digitfield(f)
    G=build(d,False,27,[(-46,7,1),Q['east']])
    L=ring(d,Q['east'])
    print('Final eastern orbit',t,len(L),'attached',H in L,'guard',len(G['loops']),len(G['guard']),len(G['ports']),G['failed'])
    if not (set(L)<=G['guard'] and not G['failed'] and not G['outside']):return
    spec={idx(v):(v[2],d[idx(v)],cost[d[idx(v)]])for v in G['ports']}
    check(len(spec)==len(G['ports']))
    test=chains(spec)
    limits={r['pose']:r for r in improve(q,False,27,[(-46,7,1),Q['east']])}
    def label(j):return j%132-55,j//132-76,spec[j][0]
    cand=[]
    for p in G['ports']:
        if opposite(p)not in L:continue
        j=idx(p);z=d[j]
        paths=[(a,w)for a,w in zip(test['paths'],test['winners'])if j in a]
        lead=label(paths[0][1])if paths else ''
        g=d.copy();c=4 if 1<=z<=4 else 0;g[j]=c
        ok,key,cols=square(g,p)
        physical=step(g,p,True)
        v=p;route=[]
        for _ in range(len(L)):
            v=step(g,v);route.append(v)
            if v==Q['east']:break
        check(v==Q['east'])
        cand.append(dict(home=t,pose=p,initial=z,reads=' '.join(str((z+i)%10)for i in range((c-z)%10+1)),
                 bound=limits[p]['dynamic'],leader=lead,can_lead=int(p==lead),
                 physical=physical,frozen_steps=len(route),square_now=int(ok),digits=''.join(map(str,cols))))
    if cand:save('eastNext',list(cand[0]),cand)
    print('Possible first changes before any other switch in this guard family',[(r['pose'],r['bound'],r['reads'])for r in cand if r['can_lead']])

def main():
    events,jobs,boards=examine()
    timing(events)
    examples,rows=test46.score(jobs)
    choices=barrier46.main(examples)
    repeat46.main(choices)
    import wait46,edits46
    wait46.main(choices)
    edits46.main(choices)
    import radius46,retreat46,contact46
    radius46.main(choices)
    retreat46.main()
    event=choices[45053984503111][0]
    u,d,t,g=struct.unpack('<Q20064sQ20064s',decompress((P/'examples/contact46.gz').read_bytes()))
    recovered=dict(iter_unpack('<Q20064s',decompress((P/'witness/arrival46.gz').read_bytes())))
    check((u,d,t,g)==(event[-1],event[5],contact46.U,recovered[contact46.U]))
    import ast
    observed=[(int(r['clock']),*ast.literal_eval(r['pose']),int(r['digit']))for r in parse(out/'touches46.csv')if int(r['opening'])==45053984503111]
    with (P/'examples/contact46.csv').open()as f:
        next(f)
        check(observed==[tuple(map(int,line))for line in csv.reader(f)])
    contact46.verify(False)
    eastern()
if __name__=='__main__':main()
