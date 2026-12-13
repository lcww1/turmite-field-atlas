from pathlib import Path
import subprocess,sys,hashlib,shutil
work=Path(sys.argv[2]); old=Path(sys.argv[1])
work.mkdir(parents=True,exist_ok=True)
a=work/'anchors';a.mkdir(exist_ok=True)
rows=['LLRLR','LRLLR','LRLRR','LRLLL']
shutil.copy('depth/join.txt',work/'join.txt')
for w in rows:
 prev=Path('depth/anchors',w).read_text().splitlines()[:73]
 (a/w).write_text('\n'.join(prev+[str(clock)+' 0 0 0 0 0 0 0 0 0 0' for clock in [1000001445678,1000003312345]])+'\n')
for tag,limits in [('split',[1000001445678,1000003312345]),('direct',[1000003312345])]:
 p=work/tag;p.mkdir()
 for n in limits:
  subprocess.run(['build/batch',a,p,old,str(n),*rows],check=True)
for w in rows:
 for ext in ['.done','.zstblocks','.samples']:
  def sig(d):
   with (work/d/(w+ext)).open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
  s=sig('split')
  assert s==sig('direct')
  print(w+ext,s)
