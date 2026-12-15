"""Verify all 4T boundaries before releasing second-stage work."""
from pathlib import Path
import sys, csv, hashlib, subprocess,os,math,shutil,time
rows=[]
for r in csv.DictReader(open('freeze/predictions.csv')):
    w=r['rule']
    files=sorted(Path('runs/blocks').glob(w+'-*.txt'))
    last=files[-1].read_text().splitlines()
    flag,*data=last[0].split()
    if flag!='halfway':
        print(w,flag,"stopped at",data[0],flush=True)
        assert flag in ('verified_highway','cell_guard','grid_guard')
        rows.append([w,flag,*data[:2]])
        continue
    assert len(files)==10 and int(data[0])==4000000000000
    snap=Path('work/mid')/(w+'.zstblocks')
    with snap.open('rb') as f:assert hashlib.file_digest(f,'sha256').hexdigest()==last[-1]
    assert os.path.samefile(snap,Path('work/live')/snap.name)
    log=Path('work/mid')/(w+'.audit')
    result=subprocess.check_output(['build/audit',w,snap],text=True)
    log.write_text(result)
    lines=result.splitlines()
    name,ts,area,right,least,*rest=lines[4].split()
    assert w==name and data==lines[-1].split() and len(lines[5:])==91
    assert data[:2]==[ts,area]
    assert int(least)>1048576,(w,least,"inspect repeated directions first")
    a,x,y=map(int,data[1:4])
    slope=math.log2(a/int(r['area_2T']))
    f=a/(x*y)
    rows.append([w,flag,ts,area,least,slope,f])
    print('verified 4T',w,slope,f,flush=True)
assert len(rows)==69 and shutil.disk_usage('.').free/2**30>145
tmp=Path('work/gate.partial')
with tmp.open('w') as o:
    wr=csv.writer(o);wr.writerow(['rule','status','clock','area','window_period','beta','fill'])
    wr.writerows(rows)
os.replace(tmp,'work/4T_audited.txt')
