"""Bind the compact examples to the actual starting field and two independent logs.
Optional native reruns verify every event across the long quiet intervals."""
from pathlib import Path
import sys,csv,struct,subprocess,tempfile,json,ast
from collections import Counter
from gzip import decompress
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'examples'))
import chain38 as s
from resolve38 import need
from race29 import dump
from observe import read
from junction import predict,steps,pairs,colour,opposite
P=Path('report');B=P/'data'
start=37000000000000
def bounds():
    d=s.digits(s.at37())
    ring=s.loop(d,(45,1,0));occ=Counter(z[:2]for z in ring)
    expected=read(P/'reference/ring44.csv')
    need([(int(r['x']),int(r['y']),int(r['h']),int(r['digit']))for r in expected]==[(*v,d[s.cells(v)])for v in ring])
    ports=[opposite(v)for v in ring if v[1]>=0 and occ[v[:2]]==1]
    _,dist=predict.levels(d)
    dyn=list(steps(pairs.pair(d),500))
    costs=[]
    for z in ports:
        c=d[s.cells(z)];n=predict.price(c)
        phase=(start+4*int(colour(opposite(z),d)==colour(s.H,d)))%8
        limit=dist[z]+n-1
        first=1+next(j for j,k in enumerate(dyn) if k>=limit and (start+4*j)%8==phase)
        costs.append((z,c,n,(c+n-1)%10,phase,dist[z],limit,first))
    old=read(P/'reference/gate44.csv')
    need(len(old)==16 and sorted(costs,key=lambda x:(x[-1],x[0]))==[
        (ast.literal_eval(r['pose']),*(int(r[k])for k in ('digit','visits','read','phase','approach','active','trip')))for r in old])
def bridge():
    def put(t):return struct.pack('<20064Q',*s.field(t))
    with tempfile.TemporaryDirectory(dir='work')as folder:
        output=Path(folder)/'homes.bin'
        out=subprocess.check_output(['work/bridge38',output],input=put(s.BEGIN)+put(s.READY))
        need(out==(s.R/'switches38.csv').read_bytes() and output.read_bytes()==decompress((s.R/'chain38.gz').read_bytes()))
def late():
    t=37967481737756
    (u,*g),=struct.iter_unpack('<20065Q',decompress((P/'reference/late38.gz').read_bytes()))
    need(u==t and sum(g)==t)
    end,trace=s.trip(t,g)
    need(len(trace)==468)
    wanted=[json.loads(v)['call']for v in (P/'forecasts/reads38.jsonl').read_text().splitlines()]
    w=next(v for v in wanted if v['home']==u and v['type']=='event')
    points={tuple(r[1:3])for r in w['events']}
    need([(v,*p,c)for v,p,c,_ in trace if p[:2] in points]==[tuple(r[:5])for r in w['events']])
    d=s.digits(g)
    rows=[]
    def state(t,p,c):
        home=set(s.loop(d,s.H))
        pu=s.loop(d,s.U0);pl=s.loop(d,s.L0)
        rows.append(dict(clock=t,source=p,read=c,home=len(home),upper=len(pu),lower=len(pl),
             same=int(s.U0 in pl),upper_home=int(s.U0 in home),lower_home=int(s.L0 in home)))
    state(u,'','')
    for v,p,c,q in trace:
        k=s.cells(p)
        need(d[k]==c);d[k]=(c+1)%10
        if c in (0,4):state(v+1,p,c)
    state(w['end'],'','')
    need(d==s.digits(end))
    if '--live'not in sys.argv:dump(B,'late38',rows)
    print('Late trip',rows[0],rows[-1])

def audit(live):
    late()
    need((P/'input/thirty-seven-trillion.bin').read_bytes()==(s.R/'start37.bin').read_bytes())
    bounds()
    summary,spans=s.audit();two=s.final();both=s.forward();prior=s.prior()
    observed={}
    path=Path('work/ordinal/37040000000000/events')if live else P/'raw/walk.outer'
    with path.open()as fp:
        if not live:next(fp)
        for line in fp:
            a=line.split(',')
            t=int(a[0])
            if t<s.BEGIN:continue
            if t>=37036964577344:break
            observed[t]=tuple(map(int,a[:7]))
    reg=[json.loads(l)['call']for l in (P/'forecasts/reads38.jsonl').read_text().splitlines()]
    wanted={r['home']:r for r in reg if r['type']=='event'}
    for u in [s.BEGIN,37034201191148,s.READY,37036964576908]:
        a=s.field(u);end,z=s.trip(u,a)
        need(wanted[u]['end']==u+len(z))
        f=[(t,*p,c)for t,p,c,w in z if max(abs(p[0]),p[1],-1-p[1])>=27]
        need(f==[r[:5]for r in observed.values()if r[6]==u])
        if u==s.READY:need(end==s.field(37036964576908))
        if u==s.BEGIN:origin=wanted[u]['rank']
    need(origin==2505308565 and origin+summary[-1]["rank"]==wanted[s.READY]['rank'])
    need(wanted[37034201191148]['rank']==origin+1)
    for t,p,c,w in both:
        need(observed[t][:5]==(t,*p,c) and observed[t+1][1:4]==w)
    if not live:
        for a in summary:
            a['absolute_rank']=origin+a['rank']-1
        depth=[]
        for site,row in prior.items():
            for j,(t,n,p,w)in enumerate(row):
                d=4-j
                vs=[k for k in s.options(9,2)if s.RIGHT[(k-d)%10]=='R']
                depth.append(dict(site=site,depth=d,clock=t,count=n,pose=p,next_pose=w,allowed=' '.join(map(str,vs))))
        for name,rows in [('relay38',summary),('spans38',spans),('square38',two),('prior38',depth)]:
            dump(B,name,rows)
    print(len(summary),'rewiring trips,',len(spans),'transient connections')
    if '--bridge'in sys.argv:bridge()
if __name__=='__main__':audit('--live'in sys.argv)
