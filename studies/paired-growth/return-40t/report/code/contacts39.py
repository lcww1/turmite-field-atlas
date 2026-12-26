"""Compact replay evidence. Each file packs exits newest first."""
from windows39 import *
from gzip import compress
from hashlib import sha256
from tempfile import TemporaryFile
import csv
SZ=160512
F=P/'reference/cuts39'
W=Path('work/refine')
TOP=struct.pack('<20064Q',*A)
def whole(raw):
    return b''.join(raw[j:j+1056]for j in range(79200,-1,-1056))+raw
def codec(head,x,y,b,mode):
    return subprocess.check_output(['work/codec39',mode],input=head+x+y+b)
def encode(k):
    if k==27:
        raw=decompress(Path('work/shell27.gz').read_bytes())
        head=raw[:24];a=raw[-SZ:];b=TOP;arcs=raw[24:-SZ];trips=0
    else:
        s=(W/f'{k}.state').read_bytes()
        lo,hi,trips=struct.unpack_from('<QQQ',s)
        arcs=decompress((W/f'{k}.gz').read_bytes())
        need(len(arcs)%22==0)
        head=struct.pack('<iQQI',18,lo,hi,len(arcs)//22)
        a=whole(s[24:24+SZ//2]);b=whole(s[24+SZ//2:])
    v=codec(head,a,b,arcs,'pack')
    need(codec(head,a,b,v,'unpack')==arcs)
    raw=head+struct.pack('<Q',trips)+sha256(arcs).digest()+a+v
    out=F/f'{k}.gz'
    packed=compress(raw,compresslevel=4,mtime=0)
    if out.exists():need(decompress(out.read_bytes())==raw)
    else:out.write_bytes(packed)
    return len(packed)
def stages(keys):
    b=TOP;end=34*10**12
    for k in keys:
        f=decompress((F/f'{k}.gz').read_bytes())
        rad,lo,hi,n,ranks=struct.unpack_from('<iQQIQ',f)
        need(hi==end and rad==(27 if k==27 else 18))
        a=f[64:64+SZ];need(sum(struct.unpack('<20064Q',a))==lo)
        arcs=codec(f[:24],a,b,f[64+SZ:],'unpack')
        need(len(arcs)==22*n and sha256(arcs).digest()==f[32:64])
        if '--inner'in sys.argv and rad==18:
            state=struct.pack('<QQQ',lo,hi,ranks)+a[SZ//2:]+b[SZ//2:]
            need(subprocess.check_output(['work/inner39','18'],input=state)==arcs)
        yield lo,hi,rad,n,a,arcs,ranks
        end=lo;b=a
def score(keys,cases):
    rows=[];count=0;data=[]
    with TemporaryFile(dir='work')as stream:
        stream.write(b'\0'*24)
        for lo,hi,rad,n,a,v,ranks in stages(keys):
            data.append(dict(radius=rad,start=lo,end=hi,trips=ranks,legs=n,sha256=sha256(v).hexdigest()))
            count+=n;stream.write(v)
        # Each block is in chronological order. Reverse the block sequence.
        end=stream.tell();pos=24
        if len(data)>1:
            with TemporaryFile(dir='work')as ordered:
                for r in data:
                    size=22*r['legs'];end-=size
                    stream.seek(pos);ordered.seek(end);ordered.write(stream.read(size));pos+=size
                need(end==24);stream.seek(24);ordered.seek(24)
                while (buf:=ordered.read(2**20)):stream.write(buf)
        stream.seek(0);stream.write(struct.pack('<iQQI',rad,lo,34*10**12,count))
        stream.seek(24+22*count);stream.write(a)
        for i in [-1]+sorted(cases):
            stream.write(struct.pack('<i20064Q',i,*edit(A,ED.get(i,{}))))
        stream.seek(0);out=subprocess.check_output(['work/shell39'],stdin=stream).decode().splitlines()
    cols="index test clock reference offset steps excursions shifts x y h colour balance".split()
    rows=[dict(zip(cols,line.split(','),strict=True))for line in out]
    need([int(r['index'])for r in rows]==[-1]+sorted(cases) and rows[0]['test']=='open')
    print(rad,lo,count,Counter(r['test']for r in rows[1:]),flush=True)
    return rows,data
def main():
    outer,x=score([27],ALL);dump(B,'shell27',outer)
    more={int(r['index'])for r in outer if r['test']=='unaligned'}
    need(len(more)==12 and sum(r['test']=='transition' for r in outer)==91)
    inner,y=score(list(range(3399,3272,-1)),more)
    dump(B,'shell18',inner);dump(B,'exits39',x+y)
if __name__=='__main__':main()
