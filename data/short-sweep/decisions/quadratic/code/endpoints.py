"""Use a disposable copy of the frozen Turmite Golly bridge as argv[1].
argv[2] must be a fresh run directory. Run from quadratic/."""
from pathlib import Path
import hashlib,sys,csv,json
sys.path.insert(0,str(Path(sys.argv[1]).resolve()/'src'))
import bridge
dest=Path(sys.argv[2]);dest.mkdir(parents=True,exist_ok=False)
assert __debug__ and bridge.DEFAULT_GOLLY_VERSION=='5.0'
rows=[]
for z in csv.DictReader(open('results/records.csv')):
    if int(z['p']) or int(z['r']) or int(z['index']) or int(z['k']) not in (0,4,16):continue
    n=len(z['word']); stem=f"k{z['k']}-p0-r0-i0-n{n}"
    seed=bridge.load(Path('samples')/(stem+'.json'))
    tape,reads=(Path('samples')/(stem+'.tape')).read_text().splitlines()
    x=y=h=0
    target=(-int(z['site_x_proof']),-int(z['site_y_proof']))
    a,b=int(z['last_departure']),int(z['old_read'])
    table={(x,y):c for x,y,c in seed['cells']}
    assert b-a==int(z['witness_lag'])
    prev=None
    for t in range(b+2):
        c=table.get((x,y),0)
        assert int(reads[t%len(tape)])==c and tape[t%len(tape)]==z['word'][c]
        if t in (a,a+1,b,b+1):
            if t in (a,b):
                assert (x,y)==target and c==(3 if t==a else 4)
                if t==b:assert prev==a
            expected=dict(seed,step=t,head=[x,y,h,1],cells=[[u,v,q] for (u,v),q in table.items() if q])
            report,state=bridge.run_golly(seed,t,dest/stem,str(t),monitor=False)
            assert report['status']=='PASS',report
            assert bridge.canonical(state)==bridge.canonical(expected)
            rows.append((stem,t,x,y,h,c,str(target),table.get(target,0),len(state['cells']),bridge.digest(state)))
        if (x,y)==target:prev=t
        table[x,y]=(c+1)%n
        h=(h+(1 if z['word'][c]=='R' else -1))%4
        x+=(0,1,0,-1)[h];y+=(1,0,-1,0)[h]
assert len(rows)==24
z=csv.writer(sys.stdout,lineterminator='\n')
z.writerow(['seed','step','x','y','heading','read','monitored_site','monitored_colour','nonzero','state_sha256'])
z.writerows(rows)
