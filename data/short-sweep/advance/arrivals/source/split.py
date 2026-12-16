"""Decode the terminal states and earlier candidate pools."""
import csv,ctypes as C,ctypes.util,struct,zlib
from pathlib import Path
s=Path("input/1000000000000.snap").read_bytes()
word="LLRLRRLLLLLLLLLLLR"
prefix=f"SW12-1 {word}\n".encode()
assert s.startswith(prefix) and zlib.crc32(s[:-4])==int.from_bytes(s[-4:],"little")
t,n,x,y,d,w,e,b,a,meta=struct.unpack_from("<QQ7i4xQ",s,len(prefix))
assert (t,n,x,y,d)==(10**12,13369,0,0,0)
lib=C.CDLL(ctypes.util.find_library("zstd")or "/opt/homebrew/lib/libzstd.dylib")
dec=lib.ZSTD_decompress
dec.argtypes=C.c_void_p,C.c_size_t,C.c_void_p,C.c_size_t
dec.restype=C.c_size_t
i=len(prefix)+56+meta
g={}
for lo in range(b,a+1,64):
    length,=struct.unpack_from("<Q",s,i)
    i+=8
    size=(e-w+1)*min(64,a-lo+1)
    out=C.create_string_buffer(size)
    assert dec(out,size,s[i:i+length],length)==size
    i+=length
    for k,c in enumerate(out.raw):
        if c:
            assert c<=18
            g[w+k%(e-w+1),lo+k//(e-w+1)]=c
assert len(g)==n and (x,y) in g and i+4==len(s) and (sum(g.values())-t)%18==0
with open("work/slow.start","w")as f:
    print(t,n,x,y,d,file=f)
    for (x,y),c in g.items():print(x,y,c,file=f)
data=Path("input/23-late.state").read_text().splitlines(keepends=True)
i=int(data[0].split()[-1])+1
assert data[i].strip()=="608695652573 7000000000000 0 -2 2 2084"and len(data)==i+2085
for name in ("work/initial","work/check.state"):
    p=Path(name)
    if not p.exists():p.write_text("".join(data[i:]))
    else:assert p.read_text()=="".join(data[i:])
