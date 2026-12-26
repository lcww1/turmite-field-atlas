"""Continue past the first unmatched radius-18 crossing, using only verified inner counts.
Generate all successful exterior matches again. Save the state entering the interior
IMMEDIATELY BEFORE undoing each problematic excursion. No later alignment is assumed."""
from contacts39 import *
from concurrent.futures import ThreadPoolExecutor
OUT=Path('work/rejoin')
N=20064
origin=76*132+55
G=(132,1,-132,-1)
def xy(j):return j%132-55,j//132-76
def rad(j):
    x,y=xy(j)
    return max(abs(x),y,-1-y)
def unpack(raw):return list(struct.unpack('<20064Q',raw))
def pack(a):return struct.pack('<20064Q',*a)
def rewind(item):
    t,hi,b=item
    v=subprocess.check_output(['work/rewind39'],input=struct.pack('<4Q',hi,t,origin,0)+b)
    need(sum(unpack(v[16:]))==t)
    (OUT/f'{t}.ref').write_bytes(v)
    print('Actual cut',t,hi,struct.unpack('<QQ',v[:16]),flush=True)
def build():
    OUT.mkdir(exist_ok=True)
    rows={int(r['index']):r for r in read(P/'reference/shell18.csv')if r['test']=='unaligned'}
    need(len(rows)==12)
    cuts=sorted({int(r['reference'])for r in rows.values()})
    n=0;end=34*10**12;b=TOP;todo=[];legs=[]
    with TemporaryFile(dir='work')as stream, ThreadPoolExecutor(max_workers=2)as pool:
        for lo,hi,rad,k,a,arcs,_ in stages(range(3399,3272,-1)):
            need(rad==18 and hi==end)
            for t in cuts:
                if lo<t<=hi:todo.append(pool.submit(rewind,(t,hi,b)))
            n+=k
            legs.append((lo,arcs))
            end=lo;b=a
            if lo<cuts[0]:break
        stream.write(struct.pack('<iQQI',rad,lo,34*10**12,n))
        for block,arcs in reversed(legs):stream.write(arcs)
        legs.clear()
        need(stream.tell()==24+n*22)
        stream.write(b)
        for i in [-1]+sorted(rows):
            stream.write(struct.pack('<iQ20064Q',i,int(rows[i]['reference'])if i>0 else 0,*edit(A,ED.get(i,{}))))
        stream.seek(0)
        results=subprocess.check_output(['work/rescue40'],stdin=stream).decode().splitlines()
        need(len(results)==13 and results[0].startswith('-1,open,'))
        for i,line in zip(sorted(rows),results[1:],strict=True):
            need(line==','.join(rows[i].values()))
        for job in todo:job.result()
def undo_to_home(src,j,h):
    a=src.copy();path=[]
    while (j,h)!=(origin,0):
        k=j-G[h]
        need(0<=k<N and (not h%2 or k//132==j//132) and a[k]>0)
        a[k]-=1;c=a[k]%10;h=(h+(1 if 1<=c<=4 else -1))%4;j=k
        path.append((j,h,c));need(len(path)<40129)
    need(all(a[j]==a[(151-j//132)*132+j%132]for j in range(N//2)))
    return a,path
def extract():
    rows=[]
    for row in read(P/'reference/shell18.csv'):
        if row['test']!='unaligned':continue
        i=int(row['index']);t=int(row['reference']);offset=int(row['offset'])
        raw=(OUT/f'{t}.ref').read_bytes()
        j,h=struct.unpack_from('<QQ',raw)
        orig=unpack(raw[16:])
        raw=(OUT/f'{i}.alt').read_bytes()
        need(struct.unpack_from('<4q',raw)==(t+offset,j,h,t))
        a=unpack(raw[32:])
        for k in range(N):
            if rad(k)<18:a[k]=orig[k]
        need(sum(a)==t+offset)
        old,v=undo_to_home(orig,j,h)
        alt,w=undo_to_home(a,j,h)
        step=t+offset-int(row['clock'])
        j0,h0,_=w[step-1]
        need((*xy(j0),h0)==tuple(int(row[q])for q in ('x','y','h')))
        need(rad(j0)>=18 and rad(w[step][0])<18)
        z=next(k for k,(m,n) in enumerate(zip(v,w)) if m[:2]!=n[:2])
        home=sum(alt);need(home==t+offset-len(w))
        need(subprocess.check_output(['work/peel38'],input=struct.pack('<QQ',home,0)+pack(alt)).startswith(b'open,'))
        (OUT/f'{i}.home').write_bytes(pack(alt))
        print(i,'clock',home,'offset',home-sum(old),'paths',len(v),len(w),'first',z+1,xy(w[z][0]),'different counts',sum(m!=n for m,n in zip(old,alt)),flush=True)
        rows.append(dict(index=i,reference=t,offset=offset,actual_home=sum(old),edited_home=home,
            steps=len(w),first_reverse_pose_change=z+1,x=xy(w[z][0])[0],y=xy(w[z][0])[1],actual_h=v[z][1],edited_h=w[z][1],
            different_sites=sum(m!=n for m,n in zip(old,alt)),digest=sha256(pack(alt)).hexdigest()))
    dump(B,'recovery40',rows)
if __name__=='__main__':
    if '--extract' not in sys.argv:build()
    extract()
