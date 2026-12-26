"""Continue forecasts across failed openings, starting with ONE detached board.
No later snapshot, future trip count or answer is supplied to forecast().
The long test stops on survival or after 2^33 trips, whichever is first.
"""
from pathlib import Path
from links32 import H,check,cycle,predict,initial,route
from subprocess import run,PIPE
from time import monotonic
import json,sys,hashlib
ROOT=Path(__file__).resolve().parent
def code(p):
    x,y,h=p
    return 4*((y+76)*132+x+55)+h
def radius(p):
    return max(abs(p[0]),p[1],-1-p[1])
def undo(d):
    # Recover the opening home from the calculated closing board.
    b=bytearray(d);p=H
    for length in range(1,40129):
        x,y,h=p
        x-=(0,1,0,-1)[h];y-=(1,0,-1,0)[h]
        check(-55<=x<=76 and -76<=y<=75)
        i=132*(y+76)+55+x
        b[i]=c=(b[i]+9)%10
        p=x,y,(h+(1 if 1<=c<=4 else -1))%4
        if p==H:return b,length
    raise ValueError("No preceding home")
def forecast(initial_state,limit,binary,verbose=False):
    u=initial_state["home"];q=tuple(initial_state["query"])
    d=bytes(map(int,"".join(initial_state["board"])))
    check(len(d)==20064 and H not in cycle(d,q))
    total=0;scanned=0;batches=0;count=0;events=[]
    while total<limit:
        n=min(1<<27,limit-total)
        raw=run([str(binary)],input=(f"{n} 1 {code(q)}\n").encode()+d,stdout=PIPE,check=True).stdout
        line,d=raw.split(b"\n",1)
        i,start,hit,site,c,moves,trips,steps,inspected,maximum=map(int,line.split())
        check(len(d)==20064 and 1<=trips<=n)
        total+=trips
        scanned+=inspected
        batches+=steps
        if verbose:print("trips",total,"clock",u+moves,"first",i,flush=True)
        if i<0:
            check(trips==n and H not in cycle(d,q))
            u+=moves
            continue
        a,length=undo(d)
        model=predict(a,[q])
        check(start+length==moves and model["length"]==length and i==trips)
        offset,p,partner,j=model["first"]
        check(offset+start==hit and code(p)==site)
        path,flips=route(a)
        v=bytearray(a)
        for k,r in enumerate(path):
            z=code(r)//4
            if k==offset:check(v[z]==c)
            v[z]=(v[z]+1)%10
        check(v==d)
        prev=0
        for k,p,states in model["states"]:
            linked=states[0][0]
            if linked!=prev:
                count+=int(linked)
                events.append(dict(trip=total,home=u+start,clock=u+start+k,site=p,join=linked,
                        opened=count,closing=u+moves))
                prev=linked
        u+=moves
        check(prev==int(H in cycle(d,q)))
        if prev:
            nxt,_=route(d)
            j=nxt.index(q)
            val=(initial(d,q)+sum(x[:2]==q[:2] for x in nxt[:j]))%10
            break
    good=H in cycle(d,q)
    return dict(start=initial_state["home"],limit=limit,trips=total,through=u,
        moves=u-initial_state["home"],batches=batches,inspected=scanned,
        arrival=(u+j) if good else None,digit=val if good else None,
        end_sha256=hashlib.sha256(d).hexdigest(),events=events)

if __name__=="__main__":
    entry=json.loads(Path(sys.argv[1]).read_text())
    t=monotonic()
    a=forecast(entry,int(sys.argv[2]),Path(sys.argv[3]).resolve(),True)
    print(round(monotonic()-t,3),{k:v for k,v in a.items() if k!="events"},flush=True)
    Path(sys.argv[4]).write_text(json.dumps(a,indent=2)+"\n")
