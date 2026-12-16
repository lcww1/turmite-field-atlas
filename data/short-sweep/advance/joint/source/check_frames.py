"""Check short physical slices against the frozen native CPU and Golly bridge."""
import sys,json,hashlib,gzip,csv
from pathlib import Path
sys.path.insert(0,sys.argv[1])
import bridge
if not __debug__:
    raise RuntimeError("Need assertions")
frames={}
with gzip.open("output/frames.txt.gz","rt") as fp:
    for line in fp:
        if line.startswith("state"):
            mid,t,x,y,h=map(int,line.split()[1:])
            now=frames.setdefault(mid,[])
            data=dict(format=bridge.FORMAT,rule="LLRR",step=t,head=[x,y,h,1],cells=[])
            now.append(data)
        else:
            data["cells"].append(list(map(int,line.split())))
assert len(frames)==5
root=Path(sys.argv[2])
root.mkdir()
def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()
with open("output/golly.csv","w",newline="") as f:
    writer=csv.writer(f,lineterminator="\n")
    writer.writerow(["centre","clock","step_count","x","y","heading","nonzero","canonical_sha256"])
    for mid,(a,b) in sorted(frames.items()):
        assert a["step"]+32==mid==b["step"]-32
        seed=bridge.normalise(a)
        folder=root/str(mid)
        offsets=[1,31,32,33,64]
        status,rec=bridge.run_cpu(seed,[a["step"]+offset for offset in offsets],folder)
        assert status["status"]=="PASS" and len(rec)==len(offsets)
        x,y,d,_=a["head"]
        cells={(i,j):c for i,j,c in a["cells"]}
        n=0
        for z,r in zip(offsets,rec):
            while n<z:
                c=cells.get((x,y),0)
                if c==3:del cells[x,y]
                else:cells[x,y]=c+1
                d=(d+(-1 if c<2 else 1))%4
                x+=(d==1)-(d==3)
                y+=(d==0)-(d==2)
                n+=1
            ref=bridge.normalise(dict(format=bridge.FORMAT,rule="LLRR",step=a["step"]+z,
                            head=[x,y,d,1],cells=[[i,j,v] for (i,j),v in cells.items()]))
            meta,g=bridge.run_golly(seed,a["step"]+z,folder,label="g"+str(z))
            assert meta["status"]=="PASS"
            assert bridge.canonical(ref)==bridge.canonical(r["state"])==bridge.canonical(g)
            writer.writerow((mid,ref["step"],z,x,y,d,len(cells),bridge.digest(ref)))
        assert bridge.canonical(ref)==bridge.canonical(bridge.normalise(b))
        print(mid,"5 exact comparisons; actual end patch matched",flush=True)
for p in (bridge.BGOLLY,bridge.CPU,bridge.__file__):print(Path(p).name,sha(p))
