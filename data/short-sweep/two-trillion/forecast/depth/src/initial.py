from pathlib import Path
import csv,sys,hashlib,subprocess
from concurrent.futures import ThreadPoolExecutor
base=Path(sys.argv[1])
def check(q):
 w=q['rule']
 s=base/(w+'.zstblocks')
 with s.open('rb') as f: assert hashlib.file_digest(f,'sha256').hexdigest()==q['sha256']
 return subprocess.check_output(['build/overlap',w,s,'depth/anchors/'+w],text=True)
with ThreadPoolExecutor(2)as pool, open('depth/join.txt','w')as f:
 for row in pool.map(check,list(csv.DictReader(open('depth/predictions.csv')))):
  print(row,end='',file=f,flush=True)
assert len(Path('depth/join.txt').read_text().splitlines())==92
