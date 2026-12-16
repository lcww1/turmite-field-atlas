"""Check both sides of the retreat cut for every gap that requires it."""
from pathlib import Path
import os,sys,shutil,csv,hashlib,subprocess,itertools
from reconcile import stream
if not __debug__:raise RuntimeError("Use assertions")
root=Path(sys.argv[1]).resolve()
root.mkdir(exist_ok=True,parents=True)
os.environ["LEAN_PATH"]=str(root)
os.environ["LEAN_NUM_THREADS"]="1"
ver=subprocess.check_output(["lean","--version"],text=True)
assert "4.34.1" in ver
print(ver.strip())
def run(name):
    print(name,hashlib.sha256((root/(name+".lean")).read_bytes()).hexdigest(),flush=True)
    for args in [["lean","-M2000","-o",name+".olean",name+".lean"],["leanchecker","--verbose",name]]:
        p=subprocess.run(args,cwd=root,capture_output=True,text=True)
        msg=p.stdout+p.stderr
        print(msg,flush=True)
        assert p.returncode==0 and "sorryAx" not in msg
        if args[0]=="leanchecker":assert "replaying "+name in msg
shutil.copyfile("source/Radii.lean",root/"Radii.lean")
run("Radii")
profiles={}
for stage in ("earlier","shells"):
    for k,g in itertools.groupby(stream(f"output/{stage}-profiles.csv"),lambda z:z["area"]):
        profiles[k]=list(reversed(list(g)))
table=[]
for z in stream("output/exceptions.csv"):
    a=z["area"];d=z["retreat64"]
    if not d:continue
    raw=profiles[a]
    assert all(v["radius"]==i for i,v in enumerate(raw))
    n="Retreat"+str(a)
    body="import Radii\nopen Radii\nnamespace "+n+"\nset_option maxHeartbeats 9000000\nset_option maxRecDepth 4096\n"
    for k in [d-1,d]:
        pairs=[(v["requests_above"],raw[max(i-k,0)]["pool_above"]) for i,v in enumerate(raw)]
        cap=min(s//o for o,s in pairs if o)
        assert (cap<64)==(k==d-1)
        i=min((i for i,(o,s)in enumerate(pairs)if o),key=lambda i:pairs[i][1]/pairs[i][0])
        u,v=pairs[i]
        assert u*cap<=v<u*(cap+1)
        table.append(dict(area=a,retreat=k,maximum=cap,radius=i,landings=u,sites=v,slack64=v-64*u))
        h="d"+str(k)
        names=[]
        for j in range(0,len(pairs),50):
            f=h+"at"+str(j)
            names.append(f)
            body+=f"def {f} : List Counts := ["+",".join(f"({o},{s})" for o,s in pairs[j:j+50])+"]\n"
        body+=f"def {h} : List (List Counts) := ["+",".join(names)+"]\n"
        body+=f"theorem limit{k} : ∀ q, fits q {h}.flatten ↔ q ≤ {cap} := by\n  apply optimal\n  · decide +kernel\n  · decide +kernel\n"
        cmp="¬ " if cap<64 else ""
        tail="omega"if cap<64 else "decide"
        body+=f"theorem test{k} : {cmp}fits 64 {h}.flatten := by\n  rw [limit{k}]\n  {tail}\n#print axioms test{k}\n"
    (root/(n+".lean")).write_text(body+"end "+n+"\n")
    run(n)
assert len(table)==26
with open("output/retreat.csv","w",newline="")as f:
    w=csv.DictWriter(f,fieldnames=list(table[0]),lineterminator="\n")
    w.writeheader();w.writerows(table)

