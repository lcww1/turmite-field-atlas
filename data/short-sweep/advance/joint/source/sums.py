"""Independently reduce the nonzero summands in the per-line columns in Lean.
Per-line measurements, extraction of summands and site totals are external."""
from pathlib import Path
import csv,hashlib,os,shutil,subprocess,sys
if not __debug__:raise RuntimeError("Use assertions")
dest=Path(sys.argv[1]).resolve()
dest.mkdir(parents=True,exist_ok=True)
os.environ["LEAN_NUM_THREADS"]="1"
os.environ["LEAN_PATH"]=str(dest)
version=subprocess.check_output(["lean","--version"],text=True)
assert "4.34.1" in version
print(version.strip(),flush=True)
def prove(n):
    source=dest/(n+".lean")
    print(n,hashlib.sha256(source.read_bytes()).hexdigest(),flush=True)
    for args in [["lean","-M1600","-o",n+".olean",n+".lean"],["leanchecker","--verbose",n]]:
        p=subprocess.run(args,cwd=dest,capture_output=True,text=True)
        print(p.stdout,p.stderr,end="",flush=True)
        assert p.returncode==0 and "sorryAx" not in p.stdout+p.stderr
        if args[0]=="leanchecker":assert "replaying "+n in p.stdout+p.stderr
shutil.copyfile("source/Overflow.lean",dest/"Overflow.lean")
prove("Overflow")
body="import Overflow\nopen Overflow\nnamespace LineSums\nset_option maxHeartbeats 8000000\nset_option maxRecDepth 4096\n"
for n,s in [("first","output"),("second","later/output")]:
    rows=list(csv.DictReader(open(s+"/lines.csv")))
    assert len(rows)==len({(r['axis'],r['line'])for r in rows})
    assert all(int(r["sites"])//8==int(r["radius"]) and int(r["H"])<=int(r["V"])and
               int(r["boundary"])==sum(int(r[k])for k in ("U","V","below")) and
               int(r["boundary"])<=int(r["peak"])<=min(int(r["clips"]),int(r["J1"])) for r in rows)
    clauses=[]
    for col,field in zip("U V H below boundary peak J1 clips".split(),"u v heavy below boundary peak adj clips".split(),strict=True):
        items=[int(z[col])for z in rows]
        assert min(items)>=0
        a=[str(z)for z in items if z]
        print(n,field,len(items),"total lines,",len(a),"positive,",sum(items),"sum",flush=True)
        groups=[a[i:i+60]for i in range(0,len(a),60)]
        key=n+col
        body+="def "+key+" : List (List Nat) := [\n"+",\n".join("["+",".join(g)+"]"for g in groups)+"]\n"
        clauses.append(f"({key}.map List.sum).sum = {n}.{field}")
    body+="theorem "+n+"Totals : \n    "+" ∧\n    ".join(clauses)+" := by decide +kernel\n#print axioms "+n+"Totals\n"
(dest/"LineSums.lean").write_text(body+"end LineSums\n")
prove("LineSums")
