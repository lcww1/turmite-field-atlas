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
shutil.copyfile('lean/CheckCharge.lean',out/'CheckCharge.lean')
check('CheckCharge',0)

keys='area opening closing span X V Y row_net variation rho rho_end'.split()
def lit(x):
    return str(x) if x>=0 else '('+str(x)+')'
def state(last,total):
    return f'(some ({last},{total}))'
previous=0
total=0
import itertools
source=open(sys.argv[2] if len(sys.argv)>2 else 'data/raw.csv')
stream=csv.DictReader(source)
start=0
while True:
    chunk=[tuple(int(q[k]) for k in keys) for q in itertools.islice(stream,300)]
    if not chunk:break
    name=f'Fees{start//300:02}'
    decls=['import CheckCharge','open CheckCharge','namespace '+name,'set_option maxHeartbeats 4000000','set_option maxRecDepth 8000']
    for i in range(0,len(chunk),30):
        group=chunk[i:i+30]
        entries=',\n'.join('⟨'+','.join(map(lit,r))+'⟩'for r in group)
        first=state(previous,total)
        for m,a,b,w,x,v,y,z,*_ in group:
            previous=m
            total+=w*(4*w+2*x+v+abs(z)+2*y)
        last=state(previous,total)
        decls+=[f'def data{i} : List Row := [\n{entries}]',
          f'theorem ok{i} : run {first} data{i} = {last} := by decide +kernel',
          f'#print axioms ok{i}']
    (out/(name+'.lean')).write_text('\n'.join(decls+['end '+name,'']))
    check(name,len(chunk))
    start+=len(chunk)
source.close()
print('Checked rows',start,'last area',previous,'cumulative',total)

