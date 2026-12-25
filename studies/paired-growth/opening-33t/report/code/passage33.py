"""Verify the consecutive passages against archived home boards, layer
alerts and physical links. Recompute both first exits geometrically."""
import sys,json
from named33 import historic,need,read,dump,Path,B,chain,C,W
from region33 import region
sys.path.insert(0,"report/examples")
import west33

def main():
    trips,sections,events,final=west33.replay()
    a,s,boards,rank,n,t=historic()
    start=trips[0][0][2];end=trips[-1][-1][2]+1
    packet=json.loads(Path("report/examples/west33.json").read_text())
    d=bytearray(map(int,"".join(packet["board"])))
    for tr in trips:
        need(d==boards[tr[0][2]])
        need(chain.home(d)==[(*p,c)for p,c,u in tr])
    need(d==final==boards[end])
    obs=[(r["clock"],C if r["target"]=="centre" else W,r["event"]=="join",r["site"])for r in s
         if r["target"] in ("centre","western") and start<=r["clock"]<end]
    need(sorted(events)==sorted(obs))
    raw={int(r["t"]):r for r in read("report/raw/walk.links")}
    for sec in sections:
        for i in (0,301):
            p,c,u=sec[i]
            need([*p,c]==[int(raw[u][k]) for k in ("x","y","h","read")])
    box,exits=region()
    for tr in trips[1:]:
        j=next(i for i,(p,c,v) in enumerate(tr) if p[:2] not in box)
        need(tr[j][0]==(43,0,1) and tr[j][0] in exits and tr[j+3][0]==C)
    alerts={int(r["t"]):r["event"] for r in read("report/raw/walk.events")}
    p,c,u=sections[1][303]
    event=next(r for r in read("report/raw/walk.events") if int(r["t"])==u)
    need([*p,c]==[int(event[k])for k in ("x","y","h","before")])
    need(alerts[sections[0][301][2]]=="layer-11" and alerts[sections[1][303][2]]=="layer-10")
    out=[]
    for i,((p,c,u),(q,h,v)) in enumerate(zip(*sections)):
        out.append(dict(offset=i,time1=u,time2=v,first=p,second=q,read1=c,read2=h,
            same=int(p==q),turn_equal=int((1<=c<=4)==(1<=h<=4))))
    dump(B,"passages33",out)
    print("Verified the two passages, western change and layer 10.")
if __name__=="__main__":main()
