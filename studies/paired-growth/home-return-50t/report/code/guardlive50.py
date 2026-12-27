from guard47 import *
import time
def run():
    start=A
    g,L,c,bounds=candidates(A,first())
    pos=None
    with open('work/guard-alerts','w')as log,(P/'raw/walk.outer').open()as stream:
        stream.readline()
        for i in range(1,301):
            folder=Path('work/capture',str(A+i*gap))
            while not (folder/'check').is_file():
                if Path("work/flags/side-153").exists():return
                time.sleep(5)
            cap=A+i*gap
            while True:
                mark=stream.tell();line=stream.readline()
                if not line.endswith('\n'):
                    stream.seek(mark);break
                v,x,y,h,d,stamp,u=map(int,line.split(','))
                if v>=cap:
                    stream.seek(mark);break
                if u<start or d not in (0,4)or(x,y)not in g['sites']:continue
                b=capture({u})[u]
                trip=ring(b)
                seq=[]
                for j,p in enumerate(trip):
                    f=b[idx(p)]
                    q=step(b,p,True)
                    check(q==trip[(j+1)%len(trip)])
                    if u+j==v:check((x,y,h)==p and d==f)
                    if f in (0,4) and Z in ring(b):seq.append(u+j)
                start=u+len(trip)
                g,L,c,bounds=candidates(start,b)
                print('reset',v,x,y,h,d,'to',start,'orbit',len(L),'connected',bool(seq),'fresh',sorted(c.items()),file=log,flush=True)
            print(i,cap,len(L),len(c),flush=True)
if __name__=='__main__':run()
