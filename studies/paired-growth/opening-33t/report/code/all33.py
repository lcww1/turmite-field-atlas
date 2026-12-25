"""Replay from the first home after a pre-switch visit.
All five original circuits (193 upper ports) compete without a winner label.
The selection of the starting point is retrospective."""
from pathlib import Path
from experiment33 import code,decode,need,cycle,initial,home,H
from guards import cuts,R,seed,digitfield,build
import hashlib,subprocess,json,sys

folder=Path("report/reference")
def original():
    b=digitfield(cuts(R,seed())[1])
    guard=build(b,True,34,[(-45,46,3)])
    need(len(guard["loops"])==5 and len(guard["ports"])==193)
    return guard
def save():
    from guards import frames
    from race29 import read
    events=[r for r in read("work/run/walk.links") if int(r["kind"])&262144 and int(r["y"])>=0]
    last=next(r for r in events if r["read"]=="9")
    u=int(last["home"])
    v,r,d=next(a for a in frames() if a[0]==u)
    out=bytearray(d);n=len(home(out))
    need(u<=int(last["t"])<u+n)
    (folder/"after-visit33.json").write_text(json.dumps(dict(home=u,rank=r,read=int(last["t"]),
        board="".join(map(str,d))))+"\n")
def setup():
    a=json.loads((folder/"after-visit33.json").read_text())
    d=bytearray(map(int,a["board"]))
    st=original()
    start=a["home"];r=a["rank"]
    events=home(d);p=events[a["read"]-start];need(tuple(p[:3]) in st["ports"] and p[3]==9)
    for ring in st["loops"]:need(cycle(d,ring[0])==ring)
    return start+len(events),r+1,bytes(d),[min(k)for k in st["loops"]]
def simulate():
    u,r,d,qs=setup()
    taken=0;used=0;offset=0
    for i in range(128):
        n=1<<27
        v=(" ".join(map(str,[n,len(qs),*map(code,qs)]))+"\n").encode()+d
        out=subprocess.run(["work/all33"],input=v,stdout=subprocess.PIPE,check=True).stdout
        row,d=out.split(b"\n",1)
        hit,start,clock,p,c,moves,trips,batches,checked,largest=map(int,row.split())
        taken+=trips;used+=batches
        print(i,taken,u+offset+moves,hit,flush=True)
        if hit>0:
            z=dict(start=u,start_rank=r,trips=taken,batches=used,rank=r+taken-1,
                home=u+offset+start,opening=u+offset+clock,pose=list(decode(p)),
                digit=c,end=u+offset+moves,sha256=hashlib.sha256(d).hexdigest())
            print(z)
            return z
        offset+=moves
    raise ValueError("limit")
if __name__=="__main__":
    if "--save" in sys.argv:save()
    data=simulate()
    result=Path("report/data/all33.json")
    if "--check" in sys.argv:need(data==json.loads(result.read_text()))
    else:result.write_text(json.dumps(data,indent=2)+"\n")
