"""Read a natural loss and a joint delivery. Then run one explicitly edited control."""
from pathlib import Path
from hashlib import sha256
import gzip,csv,json
base=Path(__file__).resolve().parent
H=(0,0,0)
targets=[(46,6,2),(46,5,1)]
def need(ok):
    if not ok:raise ValueError('comparison failed')
def idx(p):
    x,y,h=p
    need(-55<=x<=76 and -76<=y<=75)
    return (y+76)*132+x+55
def step(d,p,write=False):
    x,y,h=p;j=idx(p);c=d[j]
    h=(h+(3 if 1<=c<=4 else 1))%4
    if write:d[j]=(c+1)%10
    return x+(h==1)-(h==3),y+(h==0)-(h==2),h
def circuit(d,start=H):
    p=start;path=[]
    while True:
        path.append(p);p=step(d,p)
        if p==start:return path
        need(len(path)<=40128)
def radius(L):return min(max(abs(x),y,-1-y)for x,y,h in L)
def replay(d,u,n,off,control=False):
    p=H;b=d[:];path=circuit(b);orig=circuit(b,targets[0])
    need(H not in orig and targets[1]in orig)
    at=[];loss=None;sites=[];outer=[];hits=[]
    for j,v in enumerate(path):
        need(p==v)
        if max(abs(v[0]),v[1],-1-v[1])>=27:outer.append([u+j,*v,b[idx(v)]])
        if j==n:need(b[idx(v)]in(0,4)and not any(z in circuit(b)for z in targets))
        p=step(b,v,True)
        if j<n:continue
        new=circuit(b)
        if j==n:
            at=[new.index(z)for z in targets]
            for z in targets:
                pref={idx(v)for v in new[:new.index(z)]}
                shares=[(i,q,b[idx(q)])for i,q in enumerate(new[new.index(p):],1)if idx(q)in pref]
                if sites:need(sites==shares)
                sites=shares
        if any(z not in new for z in targets):
            need(all(z not in new for z in targets))
            if loss is None:loss=(j-n,v)
    need(p==H and at==off)
    due=[(i,q)for i,q,c in sites if c in (0,4)]
    need(loss==(due[0]if due else None))
    end=b[:];close=u+len(path)
    for j,v in enumerate(new):
        need(p==v)
        if v in targets:hits.append([close+j,*v,b[idx(v)]])
        if max(abs(v[0]),v[1],-1-v[1])>=27:outer.append([close+j,*v,b[idx(v)]])
        p=step(b,v,True)
    need(p==H)
    if not control:
        blk=104 if n==191 else 105
        raw=(base/f'calls{blk}.json').read_bytes()
        t,limit,h,stamp=(base/'receipts.txt').read_text().splitlines()[blk-104].split(',',3)
        need(int(t)<u<int(limit)and h==sha256(raw).hexdigest())
        _,v,calls,_=next(x for x in json.loads(raw)['events'] if x[0]==u)
        need(close==v)
        for z,m in zip(targets,off):
            row=next(y for y in calls if y[1]==u+n and y[3]==list(z))
            need((row[5],row[6],row[7],row[8],row[9],row[10],row[11])==
                 (m,len(path)-n-1,len(sites),loss[0]if loss else 0,list(loss[1])if loss else [],m if z in new else 0,len(new)))
        with (base/f'outer{blk}.csv').open()as f:
            it=csv.reader(f);next(it);need(outer==[list(map(int,q))for q in it])
    print('Edited copy'if control else u,'lengths',len(path),len(new),'shared digits',[c for i,q,c in sites],'cut',loss,'reads',hits)
    return end,hits,path,new
def run():
    a,b=[bytearray(gzip.decompress((base/f'home{j}.gz').read_bytes()))for j in [104,105]]
    x=targets[0];old=circuit(a,x)
    end,miss,_,_=replay(a,51030416699768,191,[208,215])
    ext=circuit(end,x)
    need(not miss and (len(old),radius(old),len(ext),radius(ext))==(64,43,80,40))
    need(ext==circuit(b,x)and set(old)<set(ext)and all(end[idx(q)]==b[idx(q)]for q in ext))
    _,hits,path,new=replay(b,51048314474800,241,[228,235])
    need(hits==[[51048314475536,46,6,2,3],[51048314475543,46,5,1,2]])
    edit=b[:];j=idx((44,9,1));need(edit[j]==1 and a[j]==0)
    edit[j]=0
    need(circuit(edit,x)==old)
    _,sooner,path2,new2=replay(edit,51048314474800,241,[212,219],True)
    need(path==path2 and [q for q in new if q not in set(ext)-set(old)]==new2)
    need([t[0]for t in sooner]==[t[0]-16 for t in hits])
    print('Verified both physical comparisons and the 16-pose timing effect on the edited copy.')
if __name__=='__main__':run()
