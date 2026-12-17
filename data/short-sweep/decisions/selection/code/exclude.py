from pathlib import Path
import gzip,re,subprocess as sp,sys
def canon(w):
    u=w.translate(str.maketrans("LR","RL"))
    return min(s[i:]+s[:i] for s in (w,u) for i in range(len(w)))
pat=re.compile(rb'(?<![LR])[LR]{21}(?![LR])')
seen={}
for repo in map(Path,sys.argv[1:]):
    files=sp.check_output(['git','-C',repo,'ls-files','-z']).decode().split('\0')[:-1]
    sha=sp.check_output(['git','-C',repo,'rev-parse','HEAD']).decode().strip()
    def put(w):
        if w not in seen:seen[w]=[repo.name,sha,f]
    for f in files:
        for w in pat.findall(f.encode()):put(w)
        p=repo/f
        if f.endswith(('.csv','.tsv','.json','.md','.txt','.csv.gz','.tsv.gz','.txt.gz','.jsonl','.log','.proof','.lean','.js','.html','.cpp','.py')) and p.is_file():
            with (gzip.open(p,'rb') if f.endswith('.gz') else p.open('rb')) as source:
                buf=b''
                while chunk:=source.read(1<<20):
                    data=buf+chunk
                    for w in pat.findall(data):put(w)
                    buf=data[-23:]
out={}
for w,src in seen.items():
    c=canon(w.decode())
    if any('LLRLRRLLL' in (v+v) for v in (c,c.translate(str.maketrans('LR','RL')))):
        out.setdefault(c,src)
print('prior literals',len(seen),'relevant cycles',len(out))
import csv
with open('plans/exclude.csv','w',newline='') as f:
    wr=csv.writer(f)
    wr.writerow(['cycle','repository','revision','first_file'])
    for c,row in sorted(out.items()):wr.writerow([c,*row])
