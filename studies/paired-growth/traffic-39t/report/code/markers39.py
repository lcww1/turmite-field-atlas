from windows39 import *
from gzip import compress
def main():
    t,*g=struct.unpack('<20065Q',decompress((P/'examples/start460.gz').read_bytes()))
    logs=[];bases={}
    for start,stop,seed in [(0,8000000,[0]*len(A)),(t,460487119850,g)]:
        raw=struct.pack('<20066Q',start,stop,*seed)
        out=subprocess.check_output(['work/first39'],input=raw)
        while out:
            line,remaining=out.split(b'\n',1);clock,home,x,y,h,c=map(int,line.split(b','))
            f=list(struct.unpack('<20064Q',remaining[:160512]));out=remaining[160512:]
            need(sum(f)==clock and f[ix(x,y)]%10==c)
            row=dict(t=clock,home=home,x=x,y=y,h=h,c=c);print(row,flush=True);logs.append(row)
            for _ in range(clock-home):
                x-=(h==1)-(h==3);y-=(h==0)-(h==2)
                j=ix(x,y);f[j]-=1;h=(h+(-1 if RIGHT[f[j]%10]=='R'else 1))%4
            need((x,y,h)==(0,0,0))
            need(f==bases.setdefault(home,f))
    data=b''.join(struct.pack('<20065Q',u,*q)for u,q in sorted(bases.items()))
    dest=P/'examples/markers39.gz'
    if '--check' in sys.argv:need(data==decompress(dest.read_bytes()))
    else:dest.write_bytes(compress(data,mtime=0))
    dump(B,'markers39',logs)
if __name__=='__main__':main()
