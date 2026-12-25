"""Predict from each starting board, then verify by a separate physical walk."""
import json
from pathlib import Path
from ast import literal_eval
from links32 import predict,check
from last32 import schedule
from decision32 import analyse

HOME=(0,0,0)
def move(p,c):
    x,y,h=p
    h=(h+(1 if "RLLLLRRRRR"[c]=="R" else -1))%4
    return x+(0,1,0,-1)[h],y+(1,0,-1,0)[h],h

def loop(board,start):
    p=start
    visited=set()
    while p not in visited:
        visited.add(p)
        p=move(p,board[p[:2]])
    check(p==start)
    return visited

def verify(entry):
    targets=[tuple(t) for t in entry["targets"]]
    data=bytearray(map(int,"".join(entry["board"])))
    # Predict before accessing the outcome, length or absolute clock.
    prediction=predict(data,targets)
    plan=schedule(data,targets)
    decision=analyse(data,targets)
    board={(i%132-55,i//132-76):v for i,v in enumerate(data)}
    check(all(HOME not in loop(board,p) for p in targets))
    def status():
        out=[]
        for p in (targets if joined is None else targets+[partner]):
            r=loop(board,p)
            out.append((int(HOME in r),len(r)))
        return tuple(out)
    joined=None
    partner=None
    p=HOME
    states=[]
    swaps=0
    i=0
    while True:
        c=board[p[:2]]
        board[p[:2]]=(c+1)%10
        if c in (0,4):
            swaps+=1
            if joined is None:
                changed=[j for j,s in enumerate(status()) if s[0]]
                if changed:
                    partner=p[0],p[1],(p[2]+2)%4
                    joined=i,p,partner,changed[0]
            if joined is not None:states.append((i,p,status()))
        i+=1
        p=move(p,c)
        check(i<40128)
        if p==HOME:break
    check(i==prediction["length"]==entry["end"]-entry["start"])
    check(swaps==prediction["swaps"] and joined==prediction["first"])
    check(states==prediction["states"] and len(plan)==len(decision)==2)
    print("Opening",entry["start"]+joined[0],"at",joined[1],"on a trip of",i,"moves")
    for j,(a,b) in enumerate(zip(plan,decision)):
        index=-1 if j==0 else joined[3]
        events=[]
        for k,q,s in states:
            if not events or events[-1][2]!=s[index][0]:events.append((k-joined[0],q,s[index][0]))
        check(events==[item[:3] for item in literal_eval(a["history"])])
        check(events[-1][0]==a["fixed"]==b["fixed"]==b["last"])
        check(a["final"]==b["final"]==int(HOME in loop(board,literal_eval(a["query"]))))
        print(" ",a["role"],a["query"],[x[0] for x in events],"linked at home",bool(a["final"]),
              "decided with",a["lead"],"moves left")
    from snapshot32 import samples
    calls=samples(data,targets,joined,states)
    check(len(calls)==2+sum(row["toggles"] for row in plan))
    return entry["start"]+joined[0],[x["fixed"] for x in plan]

if __name__=="__main__":
    rows=json.loads(Path(__file__).with_name("approaches.json").read_text())
    results=[verify(r) for r in rows]
    check(results==[(31059595189889,[18,18]),(31088309267103,[188,188]),
                    (31099584832035,[1,45]),(31104304263416,[1,1]),
                    (31192000154892,[16,0]),(31220002548323,[14,14]),(31707021703559,[0,0]),
                    (31707021703920,[11,76]),(31797232740278,[7,0])])
    from arrival32 import paired
    paired(*rows[-3:-1])
    from centre32 import successful
    successful(rows[-1])
    print("All nine predictions and their physical replays agree.")
