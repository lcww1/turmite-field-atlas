"""Calculate the first eastbound read from the last failed closing board.
No later board, transcript or forecast enters predict()."""
from eastern46 import *

def predict(start,field):
    south=opposite(H)
    loop=ring(field,south)
    square=ring(field,H)
    check(H not in loop and Z in loop and square==[H,(1,0,1),(1,-1,2),(0,-1,3)])
    digits=[field[idx(p)] for p in square]
    # Each right turn is retained up to and including its switching visit.
    check(all(d==0 or d>=5 for d in digits))
    quiet=[(10-d)%10 for d in digits]
    n=min(quiet)
    check([j for j,q in enumerate(quiet)if q==n]==[0,3])
    # Switching the two sites exchanges the two pairs of outgoing edges.
    # Opposite of corner four is the last pose retained on the new route.
    cut=loop.index(opposite(square[3]))
    w=loop.index(Z)
    check(0<w<cut)
    route=[H]+loop[1:cut+1]
    check(not any(p[:2]==Z[:2] for p in route[:w]))
    return dict(quiet=n,first=start+4*n,route=route,cut=cut,offset=w,
                clock=start+4*(n+1)+w,read=field[idx(Z)],size=len(loop))

def main():
    frames=list(iter_unpack('<QQ20064s',decompress(Path(__file__).with_name('eastern46.gz').read_bytes())))
    last,_,f,_,_=trace(*frames[19],set())
    t=last['end']
    result=predict(t,f)
    print('From',t,'quiet laps',result['quiet'],'switch at',result['first'])
    print('Retained',result['cut'],'poses of',result['size'],'plus home. Offset',result['offset'])
    p=H;digits=[];reads=[]
    for j in range(result['quiet']+1):
        check(p==H)
        if j==result['quiet']:check((t,f)==(frames[20][0],frames[20][2]))
        for k in range(4):
            digits.append(f[idx(p)])
            p=step(f,p,True);t+=1
            if t==result['first']+1:check(len(ring(f))==384 and Z in ring(f))
    check(digits==[7,5,5,7,8,6,6,8,9,7,7,9,0,8,8,0])
    check(p==H and (t,f)==(frames[21][0],frames[21][2]))
    check(ring(f)==result['route'])
    for u,k,d in frames[21:]:
        check((t,f)==(u,d) and p==H)
        for a in ring(d):
            check(p==a)
            if p[:2]==Z[:2]:reads.append((t,p[2],f[idx(p)]))
            p=step(f,p,True);t+=1
    check(p==H and reads[0]==(result['clock'],Z[2],result['read']))
    check(reads==[(45223093019287,1,1),(45223093019291,3,2),(45223093019655,1,3),(45223093019659,3,4)])
    print('All reads at (48,7) in these trips',[(u,'NESW'[h],d)for u,h,d in reads])

if __name__=='__main__':main()
