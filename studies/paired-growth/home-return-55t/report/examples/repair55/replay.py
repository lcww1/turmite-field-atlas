"""Reproduce two physically delivered routes that had both been broken."""
from pathlib import Path
from hashlib import sha256
import csv,json,gzip
base=Path(__file__).resolve().parent
H=(0,0,0)
targets=[(36,4,0),(38,1,1),(37,3,0)]
opens=[182,186,189]
u=50007077461200
def need(ok):
    if not ok:raise ValueError('replay mismatch')
def index(p):
    x,y,h=p
    need(-55<=x<=76 and -76<=y<=75)
    return (y+76)*132+x+55
def advance(d,p,write=False):
    x,y,h=p;j=index(p);c=d[j]
    h=(h+(3 if 1<=c<=4 else 1))%4
    if write:d[j]=(c+1)%10
    return x+(h==1)-(h==3),y+(h==0)-(h==2),h
def frozen(d):
    p=H;path=[]
    while True:
        path.append(p);p=advance(d,p)
        if p==H:return path
        need(len(path)<=40128)
def run():
    data=(base/'block1.json').read_bytes()
    a,b,h,stamp=(base/'receipt.txt').read_text().strip().split(',',3)
    need(int(a)<u<int(b)and sha256(data).hexdigest()==h)
    t,v,calls,_=next(r for r in json.loads(data)['events']if r[0]==u)
    chosen=[next(z for z in calls if z[1]==u+i and z[0]=='band')for i in opens]
    d=bytearray(gzip.decompress((base/'home.gz').read_bytes()))
    need(len(d)==20064)
    p=H;last=[None]*3;breaks=[0]*3;first=[None]*3;seen=[];reads=[];lengths=[];results=[]
    for s in range(2):
        start=t
        for _ in range(40128):
            q=p;c=d[index(q)]
            if max(abs(q[0]),q[1],-1-q[1])>=27:seen.append([t,*q,c])
            if s and q in targets:reads.append((q,t-start,c))
            p=advance(d,q,True)
            if not s and t>=u+min(opens):
                L=frozen(d)
                for n,z in enumerate(targets):
                    if t<u+opens[n]:continue
                    pos=L.index(z)if z in L else 0
                    if last[n]!=pos:
                        results.append((t,q,c,z,pos));last[n]=pos
                    if t==u+opens[n]:first[n]=pos
                    if not pos and not breaks[n]:breaks[n]=t-u-opens[n]
            t+=1
            if p==H:break
        need(p==H);lengths.append(t-start)
        if not s:need(t==v)
    need(lengths==[380,348]and first==[156,167,158]and breaks==[5,1,0]and last==[160,171,158])
    need(reads==[(targets[2],158,1),(targets[0],160,8),(targets[1],171,6)])
    for n,z in enumerate(targets):
        row=chosen[n]
        need(tuple(row[3])==z and [row[5],row[8],row[10],row[11]]==[first[n],breaks[n],last[n],lengths[1]])
    with (base/'departures.csv').open()as f:
        it=csv.reader(f);next(it);need(seen==[list(map(int,line))for line in it])
    print('Changed distances, with zero for absence')
    for x in results:print(*x)
    print('Physical target reads',reads)
    print('Matched',len(seen),'outer departures over',sum(lengths),'moves')
if __name__=='__main__':run()
