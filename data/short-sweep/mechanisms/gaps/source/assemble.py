"""Assemble the physical continuation and check every reflected anchor."""
import gzip
import hashlib
import sys
from pathlib import Path
if not __debug__: raise SystemExit('Enable assertions')
work,out=map(Path,sys.argv[1:])
splits=[('partA',10346308),('partB',10877627),('partC',14500000),('partD',16000000),('partE',16777215)]
def digest(p):
    h=hashlib.sha256()
    with open(p,'rb') as f:
        for block in iter(lambda:f.read(1048576),b''):h.update(block)
    return h.hexdigest()
with open(out/'anchors.csv','w') as data, open(out/'long.csv','w') as dest:
    data.write('area,time,x,y,heading,returns,sha256,mirror_checked\n')
    prev=9780367
    last=prev
    for base,end in splits:
        path=work/base
        status=[line.split() for line in (path/'log').read_text().splitlines()]
        assert any(int(r[0])==end for r in status)
        anchors=sorted(set([*range((prev//250000+1)*250000,end+1,250000),end]))
        for m in anchors:
            file=path/f'area{m}.bin'
            sha=digest(file)
            mirror=int(m>11500000)
            if mirror:assert sha==digest(work/'fold1'/file.name)
            with file.open('rb') as f:
                word,t,M,x,y,h,r,width=f.readline().decode().strip().split()
                assert word=='LLRR' and width=='8192' and int(M)==m
                assert int(h)%2==int(t)%2
                f.seek((int(y)+4096)*8192+int(x)+4096,1)
                assert f.read(1)==b'\x00'
            data.write(','.join([M,t,x,y,h,r,sha,str(mirror)])+'\n')
        with (path/'long.csv').open() as g:
            header=next(g)
            if prev==9780367:dest.write(header)
            for line in g:
                m=int(line.split(',',1)[0])
                if m>end:break
                assert m>prev and m>last and line.endswith('\n')
                dest.write(line)
                last=m
        print(base,prev+1,end,t,sha)
        prev=end
with open(out/'final.bin.gz','wb') as dest:
    with gzip.GzipFile(fileobj=dest,filename='',mode='wb',mtime=0,compresslevel=6) as z:
        with file.open('rb') as f:
            for block in iter(lambda:f.read(1048576),b''): z.write(block)
with gzip.open(out/'final.bin.gz','rb') as f:
    assert hashlib.sha256(f.read()).hexdigest()==sha
