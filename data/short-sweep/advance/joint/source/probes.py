"""Audit the two historical subset tests and the two physical failure anchors."""
import csv,gzip,sys,collections
from pathlib import Path
from reconcile import stream,same,parent

if not __debug__:raise RuntimeError("Use assertions")
def single(path):
    rows=list(stream(str(path)))
    assert len(rows)==1
    return rows[0]

def critical():
    a=list(stream('output/cuts.csv'))
    index={(r["opening"],r["closing"]):r for r in a}
    assert len(index)==len(a)
    b=list(stream("output/second.csv"))
    assert len(b)==7
    for row in b:same(index[row["opening"],row["closing"]],row)
    print("Seven cut comparisons agree. Records with positive gain",len(index))
    exact=single("output/seedcheck.csv")
    same(exact,single("output/seedrun.csv"))
    assert (exact["area"],exact["opening"],exact["closing"])==(1429114,115770133,120460247)
    assert 5*exact["V"]**2<=11*exact["sites32"] and parent(exact)>exact["sites32"]
    for g,z in zip(stream("output/restarts.csv"),stream("output/reset_scores.csv"),strict=True):
        assert (g["opening"],g["closing"])==(z["opening"],z["closing"])
        if g["north_return"]==9224973596:
            assert g["earliest"]<=9224973596<=g["latest"]
            same(exact,dict(z,area=exact["area"],opening=z["opening"]-9224973596,closing=z["closing"]-9224973596))
    t=list(stream("output/terminal.csv"))
    assert len(t)==21626 and t[-1]["clock"]==9346843321
    for i,z in enumerate(t):
        assert z["clock"]==9346821696+i
        h,v,s=z["H"],z["V"],z["sites32"]
        assert s==207577+z["new_light"]-z["promotions"] and v+z["penalty"]==677+z["last_gain"]
        assert z["weak_slack"]==11*s-5*v*v
        assert z["joint_slack"]==132*s-35*(3*(v-h)**2+4*h*h)
        assert (z["weak_slack"]>=0)==(z["clock"]>=9346841183)
        assert (z["joint_slack"]>=0)==(z["clock"]>=9346841333)
    for z in b:
        if z["opening"]==9340743729 and z["closing"]>=t[0]["clock"]:
            q=t[z["closing"]-t[0]["clock"]]
            assert (q["sites32"],q["V"],q["H"])==(z["sites32"],z["V"],z["H"])
    print("End-piece clocks",len(t),"weak crossover 9346841183, joint crossover 9346841333")
    print("Restarted seed",parent(exact),exact["sites32"])
    with gzip.open("output/frames.txt.gz","rt")as f:
        stamps=[int(z.split()[1])for z in f if z.startswith("state")]
    assert len(stamps)==10 and len(set(stamps))==5
    with open("output/golly.csv")as f:
        assert collections.Counter(int(r["centre"]) for r in csv.DictReader(f))=={x:5 for x in set(stamps)}
    print("25 independent Golly/CPU receipt rows")

def compare(directory,raw):
    peak=single(directory/"outward_peaks.csv")
    lap=single(directory/"record_laps.csv")
    split=single(directory/"pending_survival.csv")
    assert peak["area"]==lap["area"]==split["area"]==raw["area"]
    for key in ["opening","closing","sites32"]:
        assert peak[key]==lap[key]==raw[key]
    for key in ["returns","sites"]:assert peak[key]==lap[key]
    events=list(csv.DictReader((directory/"events.csv").open()))
    lines=list(csv.DictReader((directory/"lines.csv").open()))
    def total(items,key):return sum(int(z[key]) for z in items)
    for row in events:
        p,q,o,h,g,u,v,m=(int(row[k]) for k in ["out","in","older","heavy_older","gain","U","V","H"])
        d=int(row["deficit"])
        assert 0<=h<=o<=p and g==p-q-d and g>0
        assert v==(0 if d else max(0,o-q)) and m==(0 if d else max(0,h-q))
        assert g==u+v+(g if d else 0)
    U,V,H=[total(events,k)for k in ["U","V","H"]]
    assert all(total(lines,k)==total(events,k) for k in ("U","V","H"))
    assert (U,V,H)==(split["recent_A"],split["remote_A"],raw["H"])
    assert V==raw["V"]
    A=U+V
    B=total(lines,"below")
    O=total(lines,"clips")
    L=total(lines,"boundary")
    Q=total(lines,"peak")
    J1=total(lines,"J1")
    assert A==lap["at_high_gain"]==split["A"]
    assert O==peak["O"] and Q==peak["peak"] and J1==peak["adjacent"]
    assert L==lap["L"]==peak["boundary"]==A+B==total(events,"gain")
    assert L<=Q<=O and J1>=Q
    E=J1-Q+O-L
    s=raw["sites32"]
    row=dict(area=raw["area"],start=raw["opening"],end=raw["closing"],sites=peak["sites"],s32=s,
        returns=peak["returns"],U=U,V=V,A=A,B=B,L=L,peak=Q,J1=J1,E=E,O=O,heavy=H,events=len(events))
    conditions=[
        ("joint light and heavy",35*(3*(V-H)**2+4*H**2),132*s),
        ("heavy alone",H*H,s),("older",5*V*V,11*s),("recent",3*U*U,14*s),
        ("at threshold",3*A*A,40*s),("from below",3*B*B,10*s),
        ("boundary",L*L,30*s),("age budget",10*U*U+15*V*V+12*B*B+36*E*E,144*s),
        ("record budget",A*A+2*B*B+6*E*E,24*s),("overflow square",O*O,40*s),
        ("overflow linear",64*O,peak["sites"])]
    return row,[dict(area=raw["area"],test=k,lhs=a,rhs=b,passes=int(a<=b),slack=b-a)for k,a,b in conditions]

def write(name,rows):
    with open("output/"+name+".csv","w",newline="")as f:
        w=csv.DictWriter(f,list(rows[0]),lineterminator="\n")
        w.writeheader()
        w.writerows(rows)

if __name__=="__main__":
    critical()
    if "--only" not in sys.argv:
        cases={a["area"]:a for a in stream("output/new.csv") if a["area"] in (7472366,8063730)}
        data=[];checks=[]
        for n,base in [(7472366,Path("output")),(8063730,Path("later/output"))]:
            row,rows=compare(base,cases[n])
            print(row)
            print("Failed",[z["test"] for z in rows if not z["passes"]])
            data.append(row)
            checks.extend(rows)
        write("parent",data);write("criteria",checks)
