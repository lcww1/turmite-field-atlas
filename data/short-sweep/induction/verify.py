"""Check the LRL entrance receipts and the independent smaller tests."""
from hashlib import sha256
from pathlib import Path
import csv
import subprocess
import sys

root = Path(__file__).resolve().parent
if not __debug__:
    raise RuntimeError("Assertions required")

def check(name, *args):
    subprocess.run([sys.executable,"-B",root/name,*args],check=True)

check("entrance/verify.py")
check("six/verify.py")
check("seven/verify.py")
check("ages/certify.py")
check("ages/quiet.py")
check("graph/replay.py","--small")
check("graph/physical.py")
check("graph/quiet.py","--small")
for entry in (root/"diagonal/SHA256SUMS").read_text().splitlines():
    digest,path = entry.split()
    assert sha256((root/"diagonal"/path).read_bytes()).hexdigest()==digest
assert subprocess.check_output([sys.executable,"-B","band.py"],cwd=root/"diagonal")==(
       root/"diagonal/band-check.txt").read_bytes()
with (root/"graph/quiet.csv").open() as stream:
    tests=list(csv.reader(stream))
assert [(int(x[0]),int(x[3])) for x in tests]==list(enumerate((5,27,63,164,279)))
with (root/"../excursions/bounds.csv").open() as stream:
    bound=next(r for r in csv.DictReader(stream) if r["rule"]=="LRL")
assert [int(bound[k]) for k in ("radius","radius_slice","return_count","period_factor")]==[7,16,16,66]
print("Induction receipts and small checks passed")
