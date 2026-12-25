"""Score the timestamped call against separate physical evidence."""
from named33 import historic,read,need,json,Path
from archive33 import rank
from ahead33 import run as predict,start
from guards import cuts,R,digitfield,orbit,CENTRE,flip,H
from datetime import datetime
import sys,hashlib
def main():
    root=Path("report/data")
    pred=json.loads((root/"call-3280.json").read_text())
    ip,t,c=(root/"after-call.csv").read_text().strip().split(",")
    need(int(ip)*10**10==pred["checkpoint"] and int(t)==pred["last_mirrored"]<pred["through"])
    need(datetime.fromisoformat(c.replace('Z','+00:00'))>=datetime.fromisoformat(pred["generated"]))
    logs=(root/"call-checkpoints.txt").read_text().splitlines()
    need(any("C,32800000000000," in line and line.split(" ")[0]>pred["generated"] for line in logs))
    need(pred["kind"]=="switch")
    if "--again" in sys.argv:
        r=next(predict(False))
        need(all(pred[k]==v for k,v in r.items()))
    from observe import records
    a=list(records("report/raw/walk"))
    opening=next(r for r in a if r["t"]==start)
    base,f=cuts(R,opening)
    s=set(orbit(CENTRE,digitfield(f)))
    need(len(s)==52 and H not in s and s==set(map(flip,s)))
    b=read(root/"current-blocks33.csv")
    first=next(r for r in b if int(r["start"])==base)
    items=read(root/"current-33.csv")
    actual=next(r for r in items if int(r["home"])==pred["home"])
    need(int(actual["rank"])-int(first["start_rank"])+1==pred["trips"])
    e,z,boards,_,_,_=historic()
    change=next(r for r in z if r["target"]=="centre" and r["clock"]>=base)
    need(change["event"]=="join" and change["clock"]==pred["through"] and change["home"]==pred["home"]
        and list(change["site"])==pred["pose"] and change["read"]==pred["digit"])
    physical=next(r for r in read("report/raw/walk.links") if int(r["t"])==change["clock"])
    need([int(physical[k]) for k in ("x","y","h")]==pred["pose"] and int(physical["read"])==pred["digit"])
    cut=next(r for r in z if r["target"]=="centre" and r["clock"]>change["clock"])
    need(cut["event"]=="cut")
    print("Independent opening",change["clock"],pred["trips"],"cut",cut["clock"],"after",cut["clock"]-change["clock"])
if __name__=="__main__":main()
