"""Audit every supplied long-gap row in small Lean 4.34.1 modules.
Compile with assertions enabled and a fresh destination path."""
import subprocess, sys, csv, hashlib, shutil, os, time
from pathlib import Path
if not __debug__:raise RuntimeError("Enable assertions")
out=Path(sys.argv[1]).resolve()
out.mkdir(parents=True,exist_ok=False)
os.environ["LEAN_PATH"]=str(out)
os.environ["LEAN_NUM_THREADS"]="1"
version=subprocess.check_output(['lean','--version'],text=True)
assert '4.34.1' in version
print(version.strip(),flush=True)
def check(name,count):
    dest=out/(name+'.log')
    if sys.platform=='darwin':
        while subprocess.check_output(['/usr/sbin/sysctl','-n','kern.memorystatus_vm_pressure_level'],text=True).strip()!='1':
            time.sleep(7)
    with dest.open('w') as f:
        for cmd in [['lean','-j1','-M1200','-o',name+'.olean',name+'.lean'],['leanchecker','--verbose',name]]:
            subprocess.run(cmd,cwd=out,stdout=f,stderr=subprocess.STDOUT,check=True)
    report=dest.read_text()
    assert 'sorryAx' not in report and 'replaying '+name in report
    print(name,count,hashlib.sha256((out/(name+'.lean')).read_bytes()).hexdigest(),flush=True)
shutil.copyfile('lean/CheckCounts.lean',out/'CheckCounts.lean')
check('CheckCounts',0)
keys='area opening closing sites returns gate_south U Q orphans empty extra B E J T Z A rho O T_abs Z_neg east0 vertical C I D rho_end'.split()
with open('data/audit.csv') as f:
    values=[tuple(int(row[k]) for k in keys) for row in csv.DictReader(f)]
assert len(values)==2673 and sum(w[2]<=180000000000 for w in values)==1257 and all(x[0]<y[0] for x,y in zip(values,values[1:]))
for start in range(0,len(values),180):
    chunk=values[start:start+180]
    name=f'Gaps{start//180:02}'
    decls=['import CheckCounts','open CheckCounts','namespace '+name,'set_option maxHeartbeats 4000000','set_option maxRecDepth 8000']
    for i in range(0,len(chunk),30):
        group=chunk[i:i+30]
        rows=',\n'.join('⟨'+','.join(map(str,r))+'⟩'for r in group)
        decls+=[f'def data{i} : List Row := [\n{rows}]',
          f'theorem ok{i} : data{i}.all test = true := by decide +kernel',
          f'theorem pass{i} : ∀ x ∈ data{i}, test x = true := checked _ ok{i}',
          f'#print axioms pass{i}']
    (out/(name+'.lean')).write_text('\n'.join(decls+['end '+name,'']))
    check(name,len(chunk))

