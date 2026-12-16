"""Regenerate every finite statement, build with Lean 4.34.1 and replay the kernel."""
import hashlib,sys,csv,os,shutil,subprocess,gzip
from pathlib import Path
if not __debug__:raise RuntimeError("Use assertions")
root=Path(__file__).resolve().parent.parent
folder=Path(sys.argv[1]).resolve()
folder.mkdir(parents=True,exist_ok=True)
os.environ["LEAN_PATH"]=str(folder)
os.environ["LEAN_NUM_THREADS"]="1"
version=subprocess.check_output(["lean","--version"],text=True)
assert "4.34.1" in version
print(version.strip(),flush=True)
def verify(name,n):
    p=folder/(name+".lean")
    with open(folder/(name+".log"),"w")as f:
        for args in [["lean","-M1200","-o",name+".olean",name+".lean"],["leanchecker","--verbose",name]]:
            subprocess.run(args,cwd=folder,check=True,stdout=f,stderr=subprocess.STDOUT)
    log=(folder/(name+".log")).read_text()
    assert "sorryAx" not in log and "replaying "+name in log
    print(name,n,hashlib.sha256(p.read_bytes()).hexdigest(),flush=True)
for name in ["Terminal","Boundary","Combined","Ledger"]:
    shutil.copyfile(root/"source"/(name+".lean"),folder/(name+".lean"))
    verify(name,0)
with gzip.open(root/"output/scores.csv.gz","rt") as f:
    rows=[tuple(int(r[k]) for k in ("area","V","H","sites32","W","B")) for r in csv.DictReader(f)]
assert len(rows)==65587 and all(x[0]<y[0] for x,y in zip(rows,rows[1:]))
for i in range(0,len(rows),600):
    name=f"Block{i//600:03}"
    group=rows[i:i+600]
    body=f"import Ledger\nopen Ledger\nnamespace {name}\nset_option maxHeartbeats 2000000\n"
    for j in range(0,len(group),60):
        ls=",\n".join("("+",".join(str(z) for z in row)+")"for row in group[j:j+60])
        k=j//60
        body+=f"def rows{k} : List Row := [\n{ls}]\n"
        body+=f"theorem check{k} : rows{k}.all test = true := by decide +kernel\n"
        body+=f"theorem checked{k} : ∀ x ∈ rows{k}, claim x := audit _ check{k}\n#print axioms checked{k}\n"
    (folder/(name+".lean")).write_text(body+f"end {name}\n")
    verify(name,len(group))
