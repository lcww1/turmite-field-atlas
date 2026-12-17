"""Join one more length with all its predecessors and audit the reduction."""
from pathlib import Path
import subprocess as sp
import sys
from build import check,env
stages=[61,38,55,48,42]
last=int(sys.argv[1])
batch=stages[:stages.index(last)+1]
for n in batch:check('Checked'+str(n))
tag=sp.check_output([sys.executable,'-B','result/tools/progress.py',*map(str,batch)],text=True).strip()
check(tag)
audit=sp.check_output(['lean','-j1','result/tools/Audit'+tag+'.lean'],env=env,text=True)
assert not any(s in audit for s in ('sorryAx','nativeEqTrue','error:'))
assert audit.count('depends on axioms')==5+len(batch)
(Path('result/evidence')/('Audit'+tag+'.log')).write_text(audit)
print(audit,flush=True)
if '--export' in sys.argv:sp.run([sys.executable,'-B','result/tools/status.py','--export'],check=True)
