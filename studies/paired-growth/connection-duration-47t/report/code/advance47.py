"""One input board, three fixed targets. Output is append-only per call.
The forecast process never consumes any part of the observed 46-47T path.
The reduced trip walk assumes home reflection and the existing rectangle.
"""
from pathlib import Path
from datetime import datetime,timezone
from links32 import H,initial,cycle,check,route,compress,trace
from long33 import code,undo
import hashlib,struct,json,sys,subprocess,os
P=Path("report")
BEGIN=46000000000000
END=47000000000000
BLOCK=10**10
A=132*76
Q=((44,0,2),(-45,46,3),(48,10,0))
N=("centre","western","marker")
def now():return datetime.now(timezone.utc).isoformat(timespec="milliseconds")
def digest(d):return hashlib.sha256(d).hexdigest()
def whole(s):
    check(len(s)==A)
    return bytearray(b"".join(s[j:j+132] for j in range(A-132,-1,-132))+s)
def guards(d):
    mask=bytearray(A)
    active=False
    for q in Q:
        z=cycle(d,q)
        active|=H in z
        for x,y,h in z:
            check(-55<=x<=76 and -76<=y<=75)
            mask[max(y,-1-y)*132+55+x]=1
    return mask,active

def describe(d,e,u,v,rank):
    # Contract all untouched paths, exchange the two outgoing arcs in order,
    # and evaluate each query on the resulting permutation after every swap.
    path,swaps=route(d)
    check(len(path)==v-u)
    keep={H,*Q}
    for k,p,q in swaps:keep.update((p,q))
    edges=compress(d,keep)
    link=[a for a,_ in trace(edges,Q)]
    out=[]
    for j,q in enumerate(Q):
        if link[j]:
            i=path.index(q)
            val=(initial(d,q)+sum(x[:2]==q[:2]for x in path[:i]))%10
            out.append([N[j],u+i,"read",list(q),val])
    for i,p,q in swaps:
        edges[p],edges[q]=edges[q],edges[p]
        after=[a for a,_ in trace(edges,Q)]
        for j,(a,b) in enumerate(zip(link,after)):
            if a!=b:
                value=(initial(d,p)+sum(x[:2]==p[:2]for x in path[:i]))%10
                check(value in (0,4))
                out.append([N[j],u+i,"join" if b else "cut",list(p),value])
        link=after
    check(link==[int(H in cycle(e,q))for q in Q])
    return dict(home=u,end=v,trip=rank,events=sorted(out,key=lambda x:(x[1],x[0])),
        at_close=link,before=digest(d),after=digest(e))

def stream(d,start=BEGIN,end=END,step=BLOCK):
    u=start-28;rank=internal=0
    check(whole(d[A:])==d)
    mask,attached=guards(d)
    target=start+step
    while u<end:
        cap=min(end,target)
        limit=1 if attached else cap-u
        output=subprocess.run(["work/ahead47",str(limit)],input=d[A:]+mask,
            stdout=subprocess.PIPE,check=True).stdout
        line,raw=output.split(b"\n",1)
        changed,moves,n,jump,span=map(int,line.split())
        check(n>0 and moves>0 and (not attached or n==1))
        e=whole(raw)
        v=u+moves;rank+=n;internal+=jump
        if changed or attached:
            b,length=undo(e)
            check(length==span and (n>1 or b==d))
            call=describe(b,e,v-span,v,rank)
            if call["events"]:
                yield dict(type="event",**call)
            mask,attached=guards(e)
        if v>=cap:
            # Compare with the last complete home no later than the checkpoint.
            w=v;f=e;idx=rank
            while w>cap:
                f,size=undo(f);w-=size;idx-=1
            yield dict(type="block",checkpoint=cap,home=w,rank=idx,board=digest(f),inner=internal)
            target+=step
        d=e;u=v

def seed():
    buf=(P/"input/forty-six-trillion.bin").read_bytes()
    pairs=list(struct.iter_unpack("<QQ",buf))
    check(len(pairs)==20064 and sum(x for x,y in pairs)==BEGIN)
    actual=bytearray(x%10 for x,y in pairs)
    # Recover the preceding home, then verify the 28-step prefix.
    physical=actual.copy()
    x,y,h=4,-2,2
    for j in range(28):
        x-=(0,1,0,-1)[h];y-=(1,0,-1,0)[h]
        i=(y+76)*132+x+55
        actual[i]=c=(actual[i]-1)%10
        h=(h+(1 if 1<=c<=4 else -1))%4
        check(((x,y,h)==H)==(j==27))
    check(actual==whole(actual[A:]))
    g=actual.copy()
    for j in range(28):
        check(max(abs(x),y,-1-y)<27)
        i=(y+76)*132+x+55;c=g[i];g[i]=(c+1)%10
        h=(h+(-1 if 1<=c<=4 else 1))%4
        x+=(0,1,0,-1)[h];y+=(1,0,-1,0)[h]
    check(g==physical and (x,y,h)==(4,-2,2))
    return actual
def main():
    dest=P/"forecasts/advance47.jsonl"
    if "--replay" in sys.argv:
        with dest.open()as f:
            for call,line in zip(stream(seed()),f,strict=True):
                check(json.loads(line)["call"]==call)
        print("Recomputed all forecast records.");return
    with dest.open("x")as f:
        for call in stream(seed()):
            at=now()
            print(json.dumps(dict(at=at,call=call),separators=(",",":")),file=f,flush=True)
            os.fsync(f.fileno())
            print(at,call.get("checkpoint",call["home"]),call.get("events",[])[:3],flush=True)
if __name__=="__main__":main()
