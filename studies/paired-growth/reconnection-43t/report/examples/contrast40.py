"""Check a new pair after the same growth sequence. The geometry differs."""
from return40 import *
def test():
    samples={t:g for t,k,g in iter_unpack('<QQ20064s',decompress(Path(__file__).with_name('nextvisit40.gz').read_bytes()))}
    u,l=(38,0,2),(38,-1,1)
    g=samples[T2]
    rows=controls(T2,g,u,l)
    need(sum(r['linked']for r in rows)==18)
    need(sum(r['linked']!=law(T1,tuple(map(int,r['setting'])))for r in rows)==25)
    f=bytearray(g);seen=[]
    for j,z in enumerate(trip(g)):
        m=index(z);c=f[m];f[m]=(c+1)%10
        if c in (0,4):
            new=tuple(p in trip(f)for p in (u,l))
            if new!=(seen[-1][1] if seen else (False,False)):seen.append((j,new))
    need(seen==[(165,(True,False)),(166,(True,True))])
    need(f==samples[T2+332])
    path=trip(f,write=True)
    need(len(path)==380 and path.index(u)==180 and path.index(l)==199)
    print('Observed 000001. Joins',seen,'return offsets 180 and 199.')
    if '--csv' in sys.argv:
        with open(sys.argv[sys.argv.index('--csv')+1],'w',newline='')as out:
            w=csv.DictWriter(out,rows[0].keys(),lineterminator='\n');w.writeheader();w.writerows(rows)
if __name__=='__main__':test()
