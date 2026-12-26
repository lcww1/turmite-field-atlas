"""One physical trip of 12 moves hands an 868-pose circuit to home.
The four directed arcs exclude their first pose and include their last."""
from return40 import *
def opposite(p):return p[0],p[1],p[2]^2
def arc(q,a,b):
    w=q[q.index(a)+1:]+q[:q.index(a)+1]
    return w[:w.index(b)+1]
def check():
    (t,r,g),=iter_unpack('<QQ20064s',decompress(Path(__file__).with_suffix('.gz').read_bytes()))
    need((t,r)==(39117280675316,8591090258))
    p=trip(g);q=trip(g,U)
    need(len(p)==12 and len(q)==868 and L in q and not set(p)&set(q))
    z=[opposite(s) for s in p]
    need([i for i,v in enumerate(z) if v in q]==[3,5,6,8])
    x,y,w,v=(arc(q,z[i],z[j])for i,j in ((8,6),(6,5),(5,3),(3,8)))
    need([len(x),len(y),len(w),len(v)]==[6,11,6,845])
    f=bytearray(g);digits=[];lengths=[];pairs=[]
    for i,a in enumerate(p):
        j=index(a);c=f[j];digits.append(c);f[j]=(c+1)%10
        if c in (0,4):pairs.append((i,z[i]))
        lengths.append(len(trip(f)))
    need(digits==[3,6,8,0,4,0,0,3,0,8,6,4])
    need([k for k,_ in pairs]==[3,4,5,6,8,11] and z[4]==p[0] and z[11]==p[7])
    need(lengths==[12,12,12,880,8,880,868,868,860,860,860,868])
    expect=[p[0],p[5]]+w+[p[4],p[1],p[2],p[3]]+v+[p[9],p[10],p[11],p[8]]+x+[p[7]]
    detached=[p[6]]+y
    need(trip(f)==expect and trip(f,p[6])==detached)
    need(set(expect)|set(detached)==set(p)|set(q) and not set(expect)&set(detached))
    need(len(set(q)&set(expect))==857 and set(p)-set(expect)=={(1,-1,2)})
    a=bytearray(g)
    need(trip(a,write=True)==p and a==f and trip(a,write=True)==expect)
    need(len(trip(a,U))==len(trip(a,L))==8 and H not in trip(a,U))
    for target,clock in ((U,39117280675666),(L,39117280675853)):
        need(t+12+expect.index(target)==clock)
    print('Reads',digits,'home lengths',lengths)
    print('New circuits',len(expect),len(detached),'retained',len(set(q)&set(expect)))
    print('Target offsets',expect.index(U),expect.index(L))
if __name__=='__main__':check()
