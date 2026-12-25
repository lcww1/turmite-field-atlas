"""Check first-opening clocks against physical observations and full boards."""
from all33 import original,setup,need,Path,sys,json,hashlib,home
from race29 import read,dump
from outer32 import sources
from ast import literal_eval

def main():
    live="--live" in sys.argv
    previous=json.loads(Path("report/reference/after-visit33.json").read_text())
    a=read("work/run/walk.links" if live else "report/raw/walk.links")
    ix=next(r for r in a if int(r["t"])==previous["read"])
    need(int(ix["kind"])&262144 and ix["read"]=="9" and int(ix["home"])==previous["home"])
    z=next(r for r in a if int(r["kind"])&262144 and int(r["read"]) in (0,4))
    row,d=next(sources(live))
    end=bytearray(d);tr=home(end)
    p=literal_eval(row["pose"]);t=int(row["clock"]);u=int(row["home"])
    need(p in original()["ports"] and int(z["t"])==t and int(z["home"])==u and tuple(int(z[k])for k in ("x","y","h"))==p)
    need(tuple(tr[t-u])==(*p,int(row["read"])) and int(row["read"])==int(z["read"]))
    vi=setup()
    for f in ("all33","tile33"):
        r=json.loads(Path("report/data/"+f+".json").read_text())
        b=0
        if f=="all33":
            need(r["start"]==vi[0] and r["start_rank"]==vi[1])
            b=vi[1]
            need(r["end"]==int(row["next_home"])==u+len(tr))
            need(hashlib.sha256(end).hexdigest()==r["sha256"])
        else:
            need(r["start"]==int(row["start"]) and r["internal"]+r["calls"]==r["trips"])
        need(r["opening"]==t and r["home"]==u and r["rank"]==int(row["rank"])==b+r["trips"]-1)
        need(tuple(r["pose"])==p and r["digit"]==int(z["read"]))
        print(f,"from",r["start"],"trips",r["trips"],"lead",t-r["start"],"hit",p,t,r["digit"])
if __name__=="__main__":main()
