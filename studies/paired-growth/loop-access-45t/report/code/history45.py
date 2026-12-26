"""Retrospective context, held apart from the 44–45T prospective score.
Build with the original independent capture directories. The saved subset and
digests let a reader verify it against the public physical ledgers.
"""
from test45 import *
from collections import defaultdict

def build():
    manifest=[];cases=bytearray();selected=bytearray()
    for j in range(41,45):
        folder=next(Path('..').glob(f'access-{j}T-*/report'))
        h=folder/'raw/walk.outer'
        digest=sha(h.read_bytes())
        check(digest+'  raw/walk.outer'in (folder/'SHA256SUMS').read_text())
        # Retain every departure in either marked band for follow-ups, on
        # both sides of the seam. Events below radius 27 remain unobserved.
        required={};total=0
        for u,reads in ledger(h):
            total+=1
            for t,x,y,d,c in reads:selected.extend(struct.pack('<QQbbBB',u,t,x,y,d,c))
            if any(eligible((x,y,d))and c in (0,4)for t,x,y,d,c in reads):
                required[u]=reads
        rank={int(r['home']):int(r['rank'])for r in parse(folder/'data/outer-ranks.csv')}
        check(total==len(rank))
        got=set()
        for block in sorted((folder.parent/'work/capture').glob('[0-9]*')):
            with (block/'frames.bin').open('rb')as b,(block/'frames.csv').open()as pts:
                for row in csv.reader(pts):
                    t,u,k,x,y,h0,off=map(int,row)
                    if u not in required or u in got:continue
                    got.add(u)
                    check(rank[u]==k+1 and required[u][0][0]==t)
                    b.seek(off);f=bytearray(b.read(20064))
                    for _ in range(t-u):
                        x-=D[h0][0];y-=D[h0][1];i=idx((x,y,h0));f[i]=c=(f[i]-1)%10
                        h0=(h0+(1 if 1<=c<=4 else -1))%4
                    check((x,y,h0)==H)
                    cases+=struct.pack('<QQ20064s',u,k+1,f)
        check(len(got)==len(required))
        manifest.append(dict(trillion=j,outer_sha256=digest,outer_trips=total,homes=len(got)))
        print(j,len(required),flush=True)
    save('sources',list(manifest[0]),manifest)
    for name,raw in (('prior-boards',cases),('prior-outer',selected)):
        (P/f'witness/{name}.gz').write_bytes(gzip.compress(raw,compresslevel=4,mtime=0))
def prior_events():
    for u,g in groupby(iter_unpack('<QQbbBB',decompress((P/'witness/prior-outer.gz').read_bytes())),lambda r:r[0]):
        yield u,[r[1:]for r in g]
def cases():
    frames=iter(iter_unpack('<QQ20064s',decompress((P/'witness/prior-boards.gz').read_bytes())))
    total=used=0
    for u,g in prior_events():
        total+=1
        if not any(eligible((x,y,d))and c in (0,4)for t,x,y,d,c in g):continue
        v,k,b=next(frames);check(u==v)
        p=H;d=bytearray(b);clock=u;events=[]
        while True:
            if outer(p):events.append((clock,*p,d[idx(p)]))
            p=step(d,p,True);clock+=1
            if p==H:break
            check(clock-u<=40128)
        check(events==g and 40*10**12<=u<clock<=A)
        used+=1;yield v,k,b
    check(next(frames,None)is None)
    info=parse(out/'sources45.csv')
    check(total==sum(int(r['outer_trips'])for r in info)and used==sum(int(r['homes'])for r in info))
def prior_sample():
    obs,examples=observations(cases())
    print('Retrospective',len(obs),'openings',len(examples),'two-move losses',flush=True)
    return examples
if __name__=='__main__':
    if '--build'in sys.argv:build()
    prior_sample()
