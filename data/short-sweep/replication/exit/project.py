"""Independent little-endian decoder. Emit a rigorous sufficient corner."""
import struct, sys, zlib, ctypes as ct, ctypes.util,hashlib,os,json
from pathlib import Path
from itertools import count
from collections import Counter
def project(source,dest):
    assert hashlib.sha256(source.read_bytes()).hexdigest()=='53996ef0104c73e9abadd6a7ea55c443533cddb7db1170be1a5694abbc58f4e7'
    z=ct.CDLL(os.environ.get("LIBZSTD") or ctypes.util.find_library("zstd") or 'libzstd.dylib')
    z.ZSTD_decompress.argtypes=ct.c_void_p,ct.c_size_t,ct.c_void_p,ct.c_size_t
    z.ZSTD_decompress.restype=ct.c_size_t
    data={}
    with source.open('rb')as f:
        crc=0
        def get(n):
            nonlocal crc
            b=f.read(n)
            assert len(b)==n
            crc=zlib.crc32(b,crc)
            return b
        assert get(16)==b'SW12-1 LRRLRLLR\n'
        t,n,x,y,h,l,r,b,u,count=struct.unpack('<qq7i4xQ',get(56))
        assert (t,n,x,y,h,l,r,b,u)==(3623952824064,623826624,19720,-31748,2,-14334,19728,-31748,14069)
        get(count)
        w=r-l+1
        c=0;out=ct.create_string_buffer(w*64)
        # Exact rectangle includes every site that could be touched in one
        # candidate period and every subsequent positive drift copy inside
        # the old bounding box. Omitted upper-left cells can never intervene.
        x0=x-1580;y1=y+1580;rows=[]
        for bottom in range(b,u+1,64):
            size=struct.unpack('<Q',get(8))[0]
            src=get(size);m=z.ZSTD_decompress(out,w*64,src,size)
            assert m==w*min(64,u+1-bottom)
            cells=out.raw[:m]
            c+=m-cells.count(0)
            assert not cells.translate(None,bytes(range(9)))
            for yy in range(bottom,min(bottom+64,y1+1)):
                i=(yy-bottom)*w
                rows.append(cells[i+x0-l:i+w])
        expected=struct.unpack('<I',f.read(4))[0]
        assert expected==crc and not f.read(1)and n==c
    assert len(rows)==y1-b+1 and rows[y-b][x-x0]==0
    raw=b''.join(rows)
    data=dict(clock=t,departed=c,head=[x,y,h],bounds=[l,r,b,u],corner=[x0,r,b,y1],crc=crc,corner_sha256=hashlib.sha256(raw).hexdigest())
    (dest/'detection.json').write_text(json.dumps(data,indent=2)+'\n')
    (dest/'corner.zlib').write_bytes(zlib.compress(raw,9))
    print('CRC and all labels checked',data,'nonzero corner codes',len(raw)-raw.count(0))
if __name__=='__main__':
    assert __debug__
    project(*map(Path,sys.argv[1:]))
