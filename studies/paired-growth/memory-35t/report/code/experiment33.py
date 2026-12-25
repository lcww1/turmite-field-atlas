"""First opening from an earlier home and reopening from the closing home.
The two executables take the same unlabelled inputs. Forecast is always run first.
Predictions are conditional on this rule, reachable home boards and fixed queries.
"""
from pathlib import Path
import sys,os,json,csv,subprocess,hashlib,time
from ast import literal_eval
from collections import Counter,defaultdict
from statistics import median
from race29 import frozen,read,dump,ident,poses,need,home
from survival32 import cases
from links32 import H,cycle,opposite,cost,initial
from guards import radius
from plan30 import routes
from prospective28 import traffic

W=132
LIMIT=65536
HORIZONS=(1,12,256,4096,65536)

def code(p):
    x,y,h=p
    need(-55<=x<=76 and -76<=y<=75 and 0<=h<4)
    return 4*((y+76)*W+x+55)+h
def decode(i):
    return ((i//4)%W-55,(i//4)//W-76,i%4)

def features(d,queries):
    protected=set()
    for q in queries:
        loop=set(cycle(d,q))
        need(H not in loop and not protected.intersection(loop))
        protected.update(loop)
    openings={opposite(u) for u in protected}-protected
    need(openings)
    # Relaxed route to the opposite heading plus the number of reads
    # at that cell until the turn changes, both from this one board.
    g=routes(d,[code(u) for u in openings])
    rows=[(g[code(u)],cost(initial(d,u)),traffic[code(u)//4],u) for u in openings]
    cheap=min((a+c,a,-v*(60//c),u) for a,c,v,u in rows)
    geom=min(radius(p) for p in protected)
    return dict(radius=geom,size=len(protected),ports=len(openings),
            access=min(a for a,c,v,u in rows),price=cheap[0],best=cheap[3],
            ready=sum(c==1 for a,c,v,u in rows),
            flow=max(v*(60//c) for a,c,v,u in rows),
            on_home=sum(a==0 for a,c,v,u in rows),
            min_digit=min(c for a,c,v,u in rows))

def placements(src):
    boards={(*ident(m),m["stage"]):(m,d) for f in ("frozen","changed") for m,d in frozen(src/(f+".bin"))}
    after={(*ident(r),r["stage"]):d for r,d in cases(src)}
    for r in read(src/"site-cases.csv"):
        if r["cohort"]=="earlier" or r["reason"]!="open":continue
        key=(*ident(r),r["stage"])
        m,d=boards[key]
        clock=int(r["clock"])
        need(m["clock"]==clock)
        qs=poses(r)
        meta={k:r[k] for k in ("cohort","group","trial","stage","strict")}
        meta["checkpoint"]=m["checkpoint"]
        yield dict(meta,sample="pair",home=clock,prior="",event=""),d,qs,r
        if key not in after or int(r["retained"]):continue
        q=qs[0 if int(r["switch_side"])==1 else 1]
        end=bytearray(after[key])
        before=min(map(radius,cycle(end,q)))
        length=len(home(end))
        need(length+int(r["switch_home"])==int(r["close"]) and H not in cycle(end,q))
        yield dict(meta,sample="reopen",home=int(r["close"]),prior=before,
                   event=int(r["switch_clock"])),bytes(end),[q],{}

def jobs(helper,arguments,n):
    raw=subprocess.run(["nice","-n","16","work/"+helper],input=arguments,stdout=subprocess.PIPE,check=True).stdout
    p=0;res=[]
    for _ in range(n):
        b=raw.index(b"\n",p)
        v=list(map(int,raw[p:b].split()))
        p=b+1
        end=raw[p:p+20064]
        need(len(end)==20064)
        p+=20064
        res.append((v,end))
    need(p==len(raw))
    return res

def test(inputs,limit=LIMIT):
    calls=[]
    stream=bytearray()
    for m,d,qs,record in inputs:
        f=features(d,qs)
        old=m["prior"]
        change=f["radius"]-int(old) if old!="" else ""
        calls.append(m|dict(targets=tuple(qs),delta=change)|f)
        stream.extend((" ".join(map(str,[limit,len(qs),*map(code,qs)]))+"\n").encode()+bytes(d))
    start=time.monotonic()
    left=jobs("before33",stream,len(inputs))
    split=time.monotonic()
    right=jobs("truth33",stream,len(inputs))
    print("Checked",len(inputs),"forecast and physical seconds",round(split-start,2),round(time.monotonic()-split,2),flush=True)
    for k,((pred,b),(truth,e),row,(_,d,queries,obs)) in enumerate(zip(left,right,calls,inputs,strict=True)):
        need(pred[:7]==truth and b==e,"forecast failed",row,pred,truth)
        t,begin,at,site,digit,elapsed,trips,batches,inspected,peak=pred
        need((t>0 and begin<=at<elapsed and trips==t) or (t==-1 and trips==limit))
        u=row["home"]
        hit=u+at if t>0 else ""
        r=decode(site) if t>0 else ""
        if obs and obs["switch_clock"]:
            if int(obs["switch_trip"])<=limit:
                need(t==int(obs["switch_trip"]) and hit==int(obs["switch_clock"])
                     and u+begin==int(obs["switch_home"]) and u+elapsed==int(obs["close"])
                     and r[:2]==literal_eval(obs["switch_site"]) and digit==int(obs["switch_read"]),
                     "external",t,hit,obs["switch_trip"],obs["switch_clock"])
            else:need(t==-1)
        row.update(trip=t if t>0 else "",opening_home=u+begin if hit else "",opening=hit,
           pose=r,digit=digit if hit else "",elapsed=elapsed,trips=trips,batches=batches,
           inspected=inspected,peak=peak,start_hash=hashlib.sha256(d).hexdigest(),
           end_hash=hashlib.sha256(b).hexdigest())
    return calls

def run(src,out,endpoint):
    todo=list(placements(src))
    rows=test(todo)
    for r in rows:
        r["complete"]=int(r["home"]+r["elapsed"]<=endpoint)
    dump(out,"experiment33",rows)
    for s in ("pair","reopen"):
        a=[r for r in rows if r["sample"]==s]
        print(s,len(a),Counter(r["complete"] for r in a),
              {n:sum(bool(r["trip"]) and r["trip"]<=n for r in a) for n in HORIZONS},
              {k:sum(r[k] for r in a) for k in ("trips","batches","inspected","elapsed")})
if __name__=="__main__":
    if "--dev" in sys.argv:
        out=Path("work/dev");out.mkdir(exist_ok=True)
        run(Path(sys.argv[-1]),out,32*10**12)
    else:
        folder=Path("work/preview" if "--live" in sys.argv else "report/data")
        run(folder,folder,35*10**12)
