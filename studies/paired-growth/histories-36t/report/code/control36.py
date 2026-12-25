"""Validate the small replay pack against the detailed records.
Paths are counted by departures. The saved last-use fields are one-based.
"""
import csv,gzip,io,sys,struct,json
from pathlib import Path
from named33 import extract,A
from observe import records
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'examples'))
import check as q
from ports36 import need,loc,vector,ix,RIGHT,SIZE,W,C,step,freedom,choices
from gates36 import U,L,G,loadInterval
P=Path('report');B=P/'data'
check='--check' in sys.argv
def save(name,v):
    f=B/name
    if check:need(f.read_bytes()==v,name)
    else:f.write_bytes(v)
def out(name,v):save(name+'.json',(json.dumps(v,sort_keys=True,separators=(',',':'))+'\n').encode())
def write(name,rows):
    h=io.StringIO();a=csv.DictWriter(h,fieldnames=rows[0].keys(),lineterminator='\n')
    a.writeheader();a.writerows(rows)
    save(name+'.csv',h.getvalue().encode())
def load(f):return list(csv.DictReader(f.open()))
def unpack(b):
    seq=list(struct.iter_unpack('<QQ',b));need(len(seq)==SIZE)
    return [k for k,t in seq],[t-1 for k,t in seq]
def old():
    runs,_,_,_=extract(A,'prior')
    hist=q.history()
    fields=q.sample()
    selected=[(u,v,d)for u,v,k,d in runs if u>=34*10**12]
    need([(u,d)for u,v,d in selected]==fields)
    need([v-u for u,v,d in selected]==[580,380,380])
    for i,p in ((34,A/'thirty-four-trillion.bin'),(35,P/'input/thirty-five-trillion.bin')):
        n,t=unpack(p.read_bytes())
        need(n==loadInterval(i) and n[U]==n[L]==39+2*(i-34))
        for k in G:
            last=[r[0]for r in hist['reads']if ix(*r[1:3])==k]
            if i==35:need(t[k]==last[-1])
            else:need(t[k]<34*10**12)
    branches=q.local(34,35)['gate_assignments']
    need(branches==[[r['upper'],r['lower'],r['mode'],*r['final'][2:]]for r in hist['rows']])
    return hist

def ledger(live):
    folder=Path('work/run') if live else P/'raw'
    rows=[r for r in records(folder/'walk')if r['kind']in('I','C')]
    need(len(rows)==101 or live)
    def sites(f):
        return [[int(r[z]) for z in ('t','x','y','h','read','previous','home')]for r in load(f)
         if r['x']=='45'and r['y']in('1','-2')and r.get('departure','1')=='1']
    hits=sites(folder/'walk.links')
    if not live:need(hits==sites(folder/'walk.focus'))
    base=(P/'input/thirty-five-trillion.bin').read_bytes()
    n,t=unpack(base)
    status=[];seen=0;last=n
    with (folder/'walk.bin').open('rb') as f:
        for j,r in enumerate(rows):
            f.seek(r['off']);buf=f.read(r['len'])
            m,s=unpack(buf)
            need((j or buf==base)and sum(m)==r['t']==35*10**12+j*10**10)
            need(all(i<=k for i,k in zip(last,m)));last=m
            while seen<len(hits) and hits[seen][0]<r['t']:
                u,x,y,h,c,prev,home=hits[seen];k=ix(x,y)
                need((prev,c)==(t[k],n[k]%10) and home<=u)
                t[k]=u;n[k]+=1;seen+=1
            need(all((n[k],t[k])==(m[k],s[k])for k in G))
            status.append(dict(clock=r['t'],upper=m[U],upper_last=s[U],lower=m[L],lower_last=s[L]))
    need(live or seen==len(hits))
    calls=[]
    for label,mask in [('upper',{U}),('lower',{L}),('both',G)]:
        found=next((v for v in hits[:seen] if ix(*v[1:3])in mask),None)
        row=dict(edit=label,through=rows[-1]['t'],read='',site='',actual='',edited='',first_difference='',original_pose='',other_pose='')
        if found:
            u,x,y,h,c,prev,home=found;z=x,y,h
            need(c==1 and prev<35*10**12 and step(z,c)!=step(z,9))
            row.update(read=u,site=z,actual=1,edited=9,first_difference=u+1,original_pose=step(z,1),other_pose=step(z,9))
        calls.append(row)
    print('Last checked',status[-1],'first gate reads',[r['read']for r in calls],flush=True)
    if not live:
        need(buf==(P/'resume/thirty-six-trillion.bin').read_bytes())
        data=struct.pack('<20064Q',*last);pack=q.R/'counts36.gz'
        if check:need(gzip.decompress(pack.read_bytes())==data)
        else:pack.write_bytes(gzip.compress(data,mtime=0))
        write('gate-checkpoints36',status);write('divergence36',calls)
    return last

def main(live):
    hist=old();last=ledger(live)
    b=loadInterval(35)
    cert=q.certificates()
    cert['short_proof']=q.simple(loadInterval(34),b)
    for k,v in cert.items():
        v['follow']=q.stability(b,last,v['pins'])
        print(k,v['follow'])
    if live:return
    out('tile36',hist);out('cuts36',cert)
    pins=[dict(case=k,x=loc(i)[0],y=loc(i)[1],turn=RIGHT[b[i]%10],visits_35_36=last[i]-b[i])
        for k,v in cert.items() for i in v['pins']]
    write('pinned36',pins)
    reports={};choicesTable=[];cs=[]
    for t,u in ((34,35),(35,36),(34,36)):
        name=f'{t}-{u}';a=loadInterval(t);z=loadInterval(u)
        r=q.local(t,u);reports[name]=r
        f,all_sites,_=freedom(a,z)
        print(name,r['used'],r['editable'],r['protected']['xor'],r['counts'],r['untouched_only']['distance'],flush=True)
        for i in sorted(f):
            vs,alt=choices(a[i]%10,z[i]-a[i]);x,y=loc(i)
            choicesTable.append(dict(interval=name,x=x,y=y,start=a[i]%10,uses=z[i]-a[i],end=z[i]%10,
                         matching=' '.join(map(str,vs)),alternate=' '.join(map(str,alt))))
        field=q.digits(z);circuit=q.loop(field,C);western=q.loop(field,W)
        if W not in circuit:
            contacts={q.cells(x)for x in circuit}&{q.cells(x)for x in western}
            for i in sorted(contacts-{-1}):
                cs.append(dict(interval=name,x=loc(i)[0],y=loc(i)[1],uses=z[i]-a[i],
                       turn=RIGHT[field[i]],eligible=int(i in f),unvisited=int(z[i]==a[i])))
    write('choices36',choicesTable);write('contacts36',cs);out('class36',reports)
    results=q.scanAll()
    out('pairs36',results)
    write('pairs36',[dict(field=k,**v['counts'],maximum=v['longest']['n'],focus=v['focus'])for k,v in results.items()])
    print('Scanned',[(k,q.summary(r)[:2])for k,r in results.items()])
if __name__=='__main__':main('--live'in sys.argv)
