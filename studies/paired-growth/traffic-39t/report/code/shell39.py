from windows39 import *
from gzip import decompress
def run(path):
    shell=decompress(path.read_bytes())
    rad,start,end,n=struct.unpack_from('<iQQI',shell)
    need(end==34*10**12 and all(max(abs(x),y,-1-y)>=rad for x,y in SITES))
    need(len(shell)==24+22*n+8*len(A))
    states=b''.join(struct.pack('<i20064Q',i,*edit(A,d))for i,d in [(-1,{})]+list(ED.items()))
    out=subprocess.check_output(['work/shell39'],input=shell+states).decode().splitlines()
    cols="index test clock reference offset steps excursions shifts x y h colour balance".split()
    rows=[dict(zip(cols,line.split(','),strict=True))for line in out]
    need(len(rows)==104 and rows[0]['test']=='open')
    print(rad,start,end,n,Counter(r['test']for r in rows[1:]))
    return rows
if __name__=='__main__':
    a=run(Path('work/shell27.gz'))
    dump(Path('work'),'trial39',a)
