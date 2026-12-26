"""Locate the first exclusion of edit 10 under cumulative traffic constraints."""
from windows39 import *
def main():
    triples=[(n,g)for n,*g in struct.iter_unpack('<20065Q',decompress((P/'examples/prefix39.gz').read_bytes()))]
    (t,a),(end,b),_=triples
    z=edit(A,ED[10])
    room=[u-v for (_,h,_),(_,g,_) in zip(solve(z),solve(a))for u,v in zip(h,g)]
    need(min(room)>=0 and sum(room)==34*10**12-t)
    raw=struct.pack('<QQ',t,end)+struct.pack('<120384q',*a,*b,*room)
    line,field=subprocess.check_output(['work/prefix39'],input=raw).split(b'\n',1)
    clock,home,x,y,h,c,k=map(int,line.split(b','))
    need(sum(struct.unpack('<20064Q',field))==clock+1)
    r=dict(begin=t,end=end,first=clock,excluded_after=clock+1,home=home,x=x,y=y,h=h,c=c,slot=k)
    print(r,flush=True)
    dump(B,'threshold39',[r])
    # Recover the altered trip prefix to cross-check the heading and read.
    u=list(struct.unpack('<20064Q',field))
    i=ix(x,y);u[i]-=1
    need(u[i]%10==c)
    p=(x,y,h)
    for j in range(clock-home):
        xx,yy,hh=p
        xx-=(hh==1)-(hh==3);yy-=(hh==0)-(hh==2)
        at=ix(xx,yy);u[at]-=1
        p=(xx,yy,(hh+(1 if 1<=u[at]%10<=4 else 3))%4)
    need(p==(0,0,0)and sum(u)==home)
    test=struct.pack('<20065Q',home,*u)
    from gzip import compress
    file=P/'examples/cross39.gz'
    if '--check'in sys.argv:need(decompress(file.read_bytes())==test)
    else:file.write_bytes(compress(test,mtime=0))
if __name__=='__main__':main()
