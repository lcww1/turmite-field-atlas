import hashlib, os, csv, subprocess,concurrent.futures as cf
from pathlib import Path
p = Path(os.environ["S"]) / "work/live"
def check(row):
 w=row['rule'];src=p/(w+'.zstblocks')
 assert src.stat().st_size==int(row['bytes']),(src,src.stat().st_size)
 with src.open('rb') as f:assert hashlib.file_digest(f,'sha256').hexdigest()==row['sha256'],w
 v=subprocess.check_output(['build/overlap',w,src,Path('freeze/anchors')/w],text=True)
 return v.strip()
with cf.ThreadPoolExecutor(3) as pool, open('work/joins.tmp','w') as o:
 for line in pool.map(check,list(csv.DictReader(open('freeze/inputs.csv')))):print(line,file=o,flush=True)
os.replace('work/joins.tmp','runs/join.txt')
