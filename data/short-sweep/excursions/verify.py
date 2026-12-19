"""Check excursion bounds from the receipts, or rerun the supporting finite searches."""
import argparse
import csv
from hashlib import sha256
import io
import os
from pathlib import Path
import subprocess
import sys
import tempfile

root=Path(__file__).resolve().parent
if not __debug__:
    raise RuntimeError("Assertions required")
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument("--full",action="store_true",help="rerun the exhaustive computations (large RAM and time)")
parser.add_argument("--table",action="store_true",help="write the derived CSV to stdout only")
args=parser.parse_args()


def rows(path):
    with (root/path).open() as f:
        return list(csv.reader(f))


def table():
    out=io.StringIO()
    emit=csv.writer(out,lineterminator="\n").writerow
    emit("rule,age,age_slice,radius,radius_slice,return_count,period_factor,axis_span,diagonal_span".split(","))
    diag=rows("diagonal/steps.csv")[1:]
    age=rows("age/clocks.csv")
    radius=rows("radius/boxes.csv")
    axis=rows("axis/strip.csv")
    assert len(age)==len(radius)==11 and len(axis)==9
    for a,r,v in zip(age,radius,axis):
        w=a[0]
        assert w==r[0]==v[0]
        k=len(rows("returns/checks/"+w+".chk"))
        assert min(map(int,v[1:]))>0
        stages=[z for z in diag if z[0]==w]
        assert stages[-1][-1]=="0" and all(int(z[-1])>0 for z in stages[:-1])
        assert [int(z[2]) for z in stages]==list(range(1,len(stages)+1))
        radius_bound, columns = int(r[1])+1, int(r[5])+1
        axial = 6
        if w == "LRL":
            # The seven-row panel with odd entrance parity cannot reach x=8.
            panels=rows("../induction/seven/renewal/upper/strips/bands.csv")[1:]
            test, = [z for z in panels if z[:3] == ["7","1","1111111"]]
            assert int(test[6]) < 8 and int(test[3]) > 0
            axial = int(test[0])
            new=rows("../induction/lines/lines.csv")[-1]
            assert new[:2] == ["5","0"] and k==16
            with (root/"../induction/six/bound.csv").open() as f:
                proof, = csv.DictReader(f)
            assert int(new[5]) == 13 and int(proof["radius"]) == int(proof["cap"])+1
            assert int(proof["depth"])+1 == int(proof["columns"])
            radius_bound, columns = int(proof["radius"]), int(proof["columns"])
        emit([w,int(a[1])+4,int(a[5])+1,radius_bound,columns,k,4*k+2,axial,2+2*int(stages[-1][1])])
    return out.getvalue()


if args.table:
    print(table(),end="")
    sys.exit()
assert table()==(root/"bounds.csv").read_text()
for folder in ("local","diagonal"):
    for line in (root/folder/"SHA256SUMS").read_text().splitlines():
        digest,path=line.split()
        assert sha256((root/folder/path).read_bytes()).hexdigest()==digest, path
for folder in ("age","radius","returns","trips"):
    opts=["--full"] if args.full else []
    if folder=="trips":
        opts=["--bits","22" if args.full else "16"]
    subprocess.run([sys.executable,"-B","verify.py",*opts],cwd=root/folder,check=True)
for folder,src,out in (("oblique","frontier.py","bounds.csv"),("oblique","oblique.py","oblique.csv"),
                       ("diagonal","controls.py","controls.txt"),("local","splices.py","splices.csv")):
    assert subprocess.check_output([sys.executable,"-B",src],cwd=root/folder)==(root/folder/out).read_bytes()
with tempfile.TemporaryDirectory() as tmp:
    exe=Path(tmp)/"strip"
    subprocess.run([os.getenv("CXX","c++"),"-std=c++17","-O3",root/"axis/strip.cpp","-o",exe],check=True)
    assert b"".join(subprocess.check_output([exe,r[0]]) for r in rows("axis/strip.csv"))==(root/"axis/strip.csv").read_bytes()
if args.full:
    for folder in ("diagonal","local"):
        subprocess.run(["sh","replay.sh"],cwd=root/folder,check=True)
print("Excursion checks passed")
