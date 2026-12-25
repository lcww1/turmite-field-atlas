"""Prospective extension. Stop at the first new turn change on the protected
centre circuit or after the home group spanning 32.99 trillion."""
from guards import cuts,flip,digitfield,R,H,CENTRE,orbit,radius,opposite
from observe import need,records
import hashlib,json,datetime,time,subprocess
from pathlib import Path
def now():return datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")
B=10**10
start=3274*B
def run(live):
    raw="work/run/walk" if live else "report/raw/walk"
    while True:
        pts=list(records(raw))
        if pts[-1]["t"]>=start:break
        time.sleep(1)
    prior=next(r for r in pts if r["t"]==start)
    u,f=cuts(R,prior)
    d=digitfield(f)
    loop=set(orbit(CENTRE,d))
    need(H not in loop and set(map(flip,loop))==loop and min(map(radius,loop))>=3)
    ports=bytearray(132*76)
    for p in loop:
        x,y,h=opposite(p)
        if y>=0 and opposite(p) not in loop:ports[y*132+55+x]=1+h
    field=d[len(ports):]
    rank=0
    print("BEGIN",u,len(loop),now(),flush=True)
    for stop in [3280,3285,3290,3295,3299]:
        target=stop*B
        a=subprocess.run(["work/ahead33",str(target-u)],input=field+ports,stdout=subprocess.PIPE,check=True).stdout
        line,field=a.split(b"\n",1)
        p=line.split()
        if p[0]==b'quiet':
            need(len(field)==len(ports))
            u+=int(p[1]);rank+=int(p[2])
            data=dict(kind="quiet",checkpoint=target,through=u,trips=rank,upper=hashlib.sha256(field).hexdigest())
        else:
            tr,home,at,x,y,h,c=map(int,p[:7])
            data=dict(kind="switch",checkpoint=target,through=u+at,trips=rank+tr+1,home=u+home,
                  pose=[x,y,h],digit=c)
        if live:
            data["generated"]=now()
            data["last_mirrored"]=list(records(raw))[-1]["t"]
            path=Path("report/data")/("call-"+str(stop)+".json")
            with path.open("x") as out:out.write(json.dumps(data,indent=2)+"\n")
        print(data,flush=True)
        yield data
        if data["kind"]!="quiet":break
if __name__=="__main__":list(run(True))
