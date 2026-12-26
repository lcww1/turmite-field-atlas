"""Verify first losses, delayed returns, five target transcripts and square counts."""
from cohort44 import *
import east44
from corner44 import trace,square
from datetime import datetime,timezone
F=P/'forecasts'
def load(f):
    return [json.loads(v)for v in (F/f).read_text().splitlines()]
def timing(truth):
    from check44 import records,cuts,R,digitfield,rank
    a=load('connection44.jsonl');s=load('connection-samples.jsonl')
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
        before=(F/(stem+'44.jsonl.prior')).read_bytes()
        check(before.endswith(b'\n') and (F/(stem+'44.jsonl')).read_bytes().startswith(before)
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
def main():
    events,jobs,boards=examine()
    timing(events)
    ctrl,old,new=east44.verify()
    for u in (east44.U,east44.W):check(boards[u]==east44.boards()[u])
    save('fourSwitches',list(ctrl[0]),ctrl)
    observed=[];groups=groupby(jobs,key=lambda z:z['home'])
    for u,j in groups:observed+=trace(u,boards[u],list(j))
    check(len(observed)==len(jobs) and new in observed)
    save('corners',list(observed[0]),observed)
    print('Local shape, two-move loss, gain four',Counter((r['square'],r['two'],r['two_plus_four'])for r in observed))
    def first(test):return next(r['home']for r in jobs if test(r))
    sample=sorted(set([first(lambda r:r['back']>0),first(lambda r:r['losses']>1),
        first(lambda r:0<r['unbroken']<r['size']),east44.U,east44.V]))
    deck=b''.join(struct.pack('<Q20064s',u,boards[u])for u in sample)
    f=P/'examples/span44.gz'
    if '--write'in sys.argv:f.write_bytes(gzip.compress(deck,mtime=0))
    check(decompress(f.read_bytes())==deck)
    # Re-test the intervening two switches on the actual physical ledgers.
    raw=parse(P/'raw/walk.links')
    d=seed()
    L=[set(v[:2]for v in ring(d,q))for q in ((40,1,3),(44,0,2),(48,7,1))]
    trail=[]
    for i,S in enumerate(L):
        hits=[r for r in raw if (int(r['x']),int(r['y']))in S and int(r['read'])in (0,4)]
        for h in hits:
            trail.append(dict(loop=(20,12,28)[i],**{k:h[k] for k in ('t','home','x','y','h','read')}))
        expected=[[east44.W+215,east44.W+220,east44.U+221],[east44.U+221,east44.V+191],[east44.V+191]][i]
        check([int(h['t'])for h in hits[:len(expected)]]==expected)
    save('bridge',list(trail[0]),trail)
    print('Checked',len(sample),'small replay boards')
if __name__=='__main__':main()
