"""Two natural eastern excursions and a conditional test on copies of the exit field.
The local test supplies entry poses. It cannot predict when the real ant enters."""
from return40 import *
from itertools import product
def passage(d,y):
    p=(46,y,1);log=[]
    while 46<=p[0]<48:
        j=index(p);c=d[j];d[j]=(c+1)%10
        log.append((*p,c));p=jump(p,c);need(len(log)<1000)
    return p,log
def earliest(src):
    for n in range(1,4):
        hits=[]
        for word in product((11,13,15,17),repeat=n):
            d=bytearray(src)
            for y in word:
                p,_=passage(d,y)
                if p[0]==48:
                    hits.append((word,p));break
        if hits:return sorted(hits)
    return []
def check():
    cases=list(iter_unpack('<QQ20064s',decompress(Path(__file__).with_suffix('.gz').read_bytes())))
    need([r[0]for r in cases]==[39652585114368,39680744585436])
    expect=[((11,11),(48,13,1))]
    for i,(t,r,g)in enumerate(cases):
        old=earliest(g)
        f=bytearray(g);v=trip(f,write=True)
        need(len(v)==(892,596)[i] and max(z[0] for z in v)==47)
        need(earliest(f)==expect)
        if i==0:need([z[0]for z in old]==[(11,11,13),(11,13,11),(13,11,11)])
        else:need(old==expect)
        for y in [13,14]:
            j=index((47,y));need(g[j]==8+i and f[j]==(9+i)%10)
        print(t,r,len(v),'furthest east',max(z[0]for z in v),'local entries',old,'to',expect)
    need([y for y in range(1,45,2) if passage(f.copy(),y)[0][0]==48]==[5,7])
    v,path=passage(f,11)
    need(v==(45,10,3) and path==[(46,11,1,0),(46,10,2,9)])
    print('First',path,v)
    v,path=passage(f,11)
    need(v==(48,13,1) and path==[(46,11,1,1),(46,12,0,6),(47,12,1,1),(47,13,0,0)])
    print('Second',path,v)
if __name__=='__main__':check()
