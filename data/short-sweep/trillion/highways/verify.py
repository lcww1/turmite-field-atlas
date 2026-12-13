import hashlib, csv, subprocess, concurrent.futures, os, shutil
from pathlib import Path
out=Path('highways')
(out/'traces').mkdir(parents=True)
(out/'logs').mkdir()
inputs=sorted(csv.DictReader(open('inputs/targets.csv')),key=lambda r:-int(r['path_hint']))
hw=Path(os.environ['HW'])/'data'
controls={r['rule']:r for r in csv.DictReader(open(hw/'highways.csv'))}
shutil.copy('inputs/targets.csv',out)
for filename in ['verify.py','detect.cpp','walker.hpp']:
    shutil.copy('src/'+filename,out)
def verify(r):
    word=r['word']
    t=(int(r['path_hint'])//65536+2)*65536
    trace=out/'traces'/f'{word}.csv'
    proc=subprocess.run(['build/detect',word,str(t)],capture_output=True)
    (out/'logs'/word).write_bytes(proc.stderr)
    info=[r['role'],word,t]
    if proc.returncode:
        print(word,proc.stderr,flush=True)
        return info+['failed']
    a,b=proc.stderr.decode().splitlines()
    p,x,y=map(int,a.split()[1:])
    path,pose,full=map(int,b.split()[1:])
    trace.write_bytes(proc.stdout)
    ok=[p,x,y,path]==[int(r[k]) for k in ('period','east','north','path_hint')]
    if r['role']=='control':
        ok &= proc.stdout==(hw/'traces'/trace.name).read_bytes() and [pose,full]==[int(controls[word][k]) for k in ('pose_onset','full_onset')]
    row=info+['match' if ok else 'review',p,x,y,path,pose,full,hashlib.sha256(proc.stdout).hexdigest()]
    print(row[:-1],flush=True)
    return row
with concurrent.futures.ThreadPoolExecutor(7) as pool:
    results=list(pool.map(verify,inputs))
with (out/'verified.csv').open('w') as f:
    w=csv.writer(f,lineterminator='\n')
    w.writerow('role,word,window_start,comparison,period,east,north,path,pose,full,trace_sha256'.split(','))
    w.writerows(results)
