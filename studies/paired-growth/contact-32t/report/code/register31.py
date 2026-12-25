"""Save both original lists and the full-chain calls before running."""
import csv,ast,sys
from pathlib import Path
from paths31 import chains,ix,need

def show(i, p):
    return (i%132-55,i//132-76,p[i][0])

def records(folder):
    rows=[]
    for name in ("junction","next-ports"):
        p={}
        for r in csv.DictReader((folder/(name+'.csv')).open()):
            if name=='junction':
                x,y,h=ast.literal_eval(r["port"])
                v=int(r["initial"])
            else:
                x,y,h,v=(int(r[k]) for k in ("x","y","h","digit"))
            j=ix(x,y)
            need(j not in p)
            p[j]=h,v,int(r["visits"])
        a=chains(p)
        print(name,len(p),"prior",len(a["prior"]),"full",len(a["winners"]),"longest",max(map(len,a["paths"])),"cycles",len(a["cycles"]))
        for k,path in enumerate(a["paths"]+a["cycles"]):
            winner=a["winners"][k] if k<len(a["paths"]) else None
            for z,j in enumerate(path):
                rows.append(dict(family=name,component=k,offset=z,length=len(path),pose=show(j,p),
                        digit=p[j][1],cost=p[j][2],prior=int(j in a["prior"]),first_visit=int(not z and winner!=None),
                        first_switch=int(j==winner),leader=show(winner,p) if winner!=None else ""))
    return rows

if __name__=="__main__":
    folder=Path("report/data" if "--end" in sys.argv else "report/reference")
    rows=records(folder)
    file=folder/"chains31.csv"
    if "--check" in sys.argv:
        need(list(csv.DictReader(file.open()))==[{k:str(v) for k,v in r.items()} for r in rows])
    else:
        with file.open("w")as f:
            w=csv.DictWriter(f,fieldnames=rows[0],lineterminator="\n")
            w.writeheader()
            w.writerows(rows)
