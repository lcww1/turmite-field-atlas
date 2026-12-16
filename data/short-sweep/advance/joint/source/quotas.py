"""Check all radial threshold inequalities in the kernel."""
from pathlib import Path
from reconcile import stream
import csv,hashlib,os,shutil,subprocess,sys
if not __debug__:raise RuntimeError("Enable assertions")
dest=Path(sys.argv[1]).resolve()
dest.mkdir(parents=True,exist_ok=True)
os.environ["LEAN_PATH"]=str(dest)
os.environ["LEAN_NUM_THREADS"]="1"
version=subprocess.check_output(["lean","--version"],text=True)
assert "4.34.1" in version
print(version.strip(),flush=True)
shutil.copyfile("source/Radii.lean",dest/"Radii.lean")
rows=list(stream("output/radii.csv"))
text="import Radii\nopen Radii\nnamespace Quotas\nset_option maxHeartbeats 9000000\nset_option maxRecDepth 4096\n"
for area,q in [(7472366,225),(8063730,289)]:
    a=[z for z in rows if z["area"]==area]
    assert [r["radius"]for r in reversed(a)]==list(range(len(a)))
    points=[f"({r['requests_above']},{r['pool_above']})" for r in a]
    print(area,"radii",len(a),"quota",q)
    name="counts"+str(area)
    groups=[]
    for k in range(0,len(points),50):
        g=name+"block"+str(k)
        text+="def "+g+" : List Counts := ["+",".join(points[k:k+50])+"]\n"
        groups.append(g)
    text+="def "+name+" : List (List Counts) := ["+",".join(groups)+"]\n"
    text+=f"theorem bound{area} : ∀ k, fits k {name}.flatten ↔ k ≤ {q} := by\n"
    text+="  apply optimal\n  · decide +kernel\n  · decide +kernel\n"
    text+=f"#print axioms bound{area}\n"
(dest/"Quotas.lean").write_text(text+"end Quotas\n")
for name in ["Radii","Quotas"]:
    print(name,hashlib.sha256((dest/(name+".lean")).read_bytes()).hexdigest(),flush=True)
    for args in [["lean","-M1800","-o",name+".olean",name+".lean"],["leanchecker","--verbose",name]]:
        p=subprocess.run(args,cwd=dest,capture_output=True,text=True)
        print(p.stdout,p.stderr,end="",flush=True)
        assert p.returncode==0 and "sorryAx" not in p.stdout+p.stderr
        if args[0]=="leanchecker":assert "replaying "+name in p.stdout+p.stderr
