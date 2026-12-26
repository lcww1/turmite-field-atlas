from cohort45 import *
from column45 import FIRST,LAST,TARGET,examine as track
from test45 import stored
def compare(frames,source):
    boards={u:d for u,k,d in frames if u in (FIRST,LAST,LAST+476)}
    d=boards[FIRST];b=boards[LAST]
    sw,j,path,f,_=replay(FIRST,d)
    orbit=ring(f,TARGET)
    sites={p[:2]for p in orbit}
    gaprows=[];selected={};times=[]
    for u,rows in source:
        if u in boards:selected[u]=rows
        if FIRST<u<LAST:gaprows.extend(r for r in rows if r[1:3]in sites)
        times.extend(t for t,x,y,h,c in rows if (x,y,h)==TARGET)
    events,w1,w2,w3,mask=track(d,b,gaprows)
    check(mask==sites and min(times)==w3[221][0])
    for w in (w1,w2,w3):check(selected[w[0][0]]==[r for r in w if outer(r[1:4])])
    check(boards[LAST+476]==replay(LAST,b)[3])
    print('Verified opening, loss and return on the column 45 example',times)
    if '--preview'in sys.argv:return
    small=P/'examples/column45'
    block=b''.join(struct.pack('<Q20064s',u,boards[u])for u in (FIRST,LAST))
    data='t,x,y,h,read\n'+''.join(','.join(map(str,r))+'\n'for r in gaprows)
    if '--write'in sys.argv:
        small.with_suffix('.gz').write_bytes(gzip.compress(block,mtime=0))
        small.with_suffix('.csv').write_text(data)
    check(small.with_suffix('.csv').read_text()==data and decompress(small.with_suffix('.gz').read_bytes())==block)
    save('column',('clock','x','y','h','read','linked','target_orbit'),
        [dict(zip(('clock','x','y','h','read','linked','target_orbit'),row))for row in events])
def main():compare(stored(),ledger(P/'raw/walk.outer'))
if __name__=='__main__':
    if '--preview'in sys.argv:
        def data():
            for i in range(47,86):
                with open('work/ordinal/'+str(A+i*gap)+'/events')as f:
                    for u,g in groupby((tuple(map(int,a))for a in csv.reader(f)),lambda x:x[6]):
                        yield u,[r[:5]for r in g]
        compare((r for n in (47,85)for r in iter_unpack('<QQ20064s',Path('work/span',str(A+n*gap)).read_bytes())),data())
    else:main()
