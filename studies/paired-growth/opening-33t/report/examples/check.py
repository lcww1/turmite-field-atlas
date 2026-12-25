#!/usr/bin/env python3
"""Small self-contained replay. Requires Python >=3.10 and C++20."""
from pathlib import Path
from tempfile import TemporaryDirectory
from subprocess import run,PIPE
import os,sys,json,hashlib
from long33 import forecast,code,H,check

base=Path(__file__).resolve().parent
def load(tag):
    return json.loads((base/tag).read_text())

def literal(entry,prediction,program):
    u=entry["home"];q=tuple(entry["query"])
    d=bytes(map(int,"".join(entry["board"])))
    jumps=0
    # This stepper writes every time. It stops at the end of each trip
    # that made an opening or at the limit of a single chunk.
    joins=[r for r in prediction["events"] if r["join"]]
    while True:
        n=1<<27
        raw=run([str(program)],input=(f"{n} 1 {code(q)}\n").encode()+d,stdout=PIPE,check=True).stdout
        row,d=raw.split(b"\n",1)
        hit,start,clock,where,read,moves,trips=map(int,row.split())
        jumps+=trips
        if hit!=-1:
            event=joins[0]
            check(hit==trips and jumps==event["trip"] and u+clock==event["clock"]
                  and u+start==event["home"] and where==code(event["site"])
                  and u+moves==event["closing"] and read in (0,4))
            joins=[r for r in joins if r["trip"]>jumps]
            if not joins:break
        else:check(trips==n and jumps<prediction["trips"])
        u+=moves
    check(jumps==prediction["trips"] and u+moves==prediction["through"] and
          hashlib.sha256(d).hexdigest()==prediction["end_sha256"])
    # Final arrival is a physical read, independently of frozen route prediction.
    x,y,h=H; a=bytearray(d)
    for offset in range(40128):
        k=code((x,y,h))//4;c=a[k]
        if (x,y,h)==q:
            check((u+moves+offset,c)==(prediction["arrival"],prediction["digit"]))
            return
        a[k]=(c+1)%10
        h=(h+(1 if "RLLLLRRRRR"[c]=="R" else -1))%4
        x+=(0,1,0,-1)[h];y+=(1,0,-1,0)[h]
        check((x,y,h)!=H and -55<=x<=76 and -76<=y<=75)
    raise ValueError("No physical arrival")

def main(folder):
    from west33 import replay
    replay()
    print("Two 301-move passages and all four changes checked.")
    programs=[]
    for f in ["before33","truth33"]:
        path=folder/f
        run([os.environ.get("CXX","c++"),"-std=c++20","-O3",str(base/(f+".cpp")),"-o",str(path)],check=True)
        programs.append(path)
    tags=["immediate","short","medium"]
    if "--long" in sys.argv: tags.append("long")
    for name in tags:
        entry=load(name+"33.json")
        guess=forecast(entry,(1<<33) if name=="long" else (1<<22) if name=="medium" else 65536,programs[0])
        expected=load(name+"-expected.json")
        check(json.loads(json.dumps(guess))==expected)
        literal(entry,guess,programs[1])
        print(name,guess["trips"],"trips,",guess["events"][-1]["clock"],"survives,",
              guess["arrival"],"arrives, digit",guess["digit"],flush=True)
if __name__=="__main__":
    with TemporaryDirectory() as tmp:
        main(Path(tmp))
