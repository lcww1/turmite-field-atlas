"""Liam Welsh (lcww1) · RLLLLRRRRR. Replay one measured home trip with Python 3.10+."""
from pathlib import Path
from hashlib import sha256
import csv,gzip,json
from datetime import datetime
root=Path(__file__).resolve().parent
H=(0,0,0);Z=(44,0,2);U=46926723120524;O=46926723120701
def check(q):
    if not q:raise ValueError('centre witness mismatch')
def site(p):
    x,y,h=p;check(-55<=x<=76 and -76<=y<=75)
    return (y+76)*132+x+55
def advance(d,p,write=False):
    x,y,h=p
    j=site(p);c=d[j];h=(h+(1 if c==0 or c>=5 else -1))%4
    if write:d[j]=(c+1)%10
    return x+(h==1)-(h==3),y+(h==0)-(h==2),h
def circuit(d,p):
    v=p;out=[]
    while True:
        out.append(v);v=advance(d,v)
        if v==p:return out
        check(len(out)<80256)
def main():
    d=bytearray(gzip.decompress((root/'centre47.gz').read_bytes()))
    check(len(d)==20064 and max(d)<=9)
    a=json.loads((root/'centre47.json').read_bytes())
    for tag,name,key in [('original','growth','original'),('strict','strict','strict')]:
        file=root/(tag+'-block.json')
        if not file.exists():file=root.parent/'forecasts'/name/'46930000000000.json'
        blob=file.read_bytes()
        digest=sha256(blob).hexdigest()
        check(digest==a[name+'_sha256'] and a[key] in json.loads(blob)['rows'])
        check(digest in a['physical_start'if tag=='original' else 'strict_receipt'])
    stamp=a['physical_start'].split(',',3)[3].replace(',','.')
    t0=datetime.fromisoformat(stamp)
    block,cap,h,ns,count=a['strict_receipt'].split(',')
    check(int(block)==93 and int(count)<93 and int(ns)/1e9<t0.timestamp())
    check(datetime.fromisoformat(a["prediction"]["at"])<t0)
    record=a['prediction']['call']
    check(record['home']==U and record['before']==sha256(d).hexdigest())
    p=H;observed=[];linked=False;segment=[];first={};arrivals=0;trace=[]
    for t in range(U,record['end']):
        check((p==H)==(t==U))
        c=d[site(p)]
        if t==O:
            check(p==(43,0,1) and c==0)
            det=circuit(d,(43,0,3))
            check(H not in det and Z in det)
            segment=det[1:]+det[:1]
        arrivals+=int(p==Z)
        q=p;p=advance(d,q,True)
        now=set(circuit(d,H))
        if (Z in now)!=linked:
            linked=not linked
            observed.append(['centre',t,'join'if linked else 'cut',list(q),c])
        if t==O:check(set(segment)<=now)
        if t>O:
            for z in segment:
                if z not in now:first.setdefault(z,t-O)
        if O-1<=t<=O+5:
            trace.append([t,*q,c,int(linked),len(set(segment)&now)])
    check(p==H and t+1==U+356 and arrivals==0 and observed==record['events'])
    check(sha256(d).hexdigest()==record['after'])
    check(len(segment)==12 and segment[8]==(43,-1,0) and Z==segment[2])
    check(not set(segment)&set(circuit(d,H)))
    actual=[first.get(z,0)for z in segment]
    print('clock x y h read centre_after poses_after')
    for row in trace:print(*row)
    check(actual==[4]*9+[1]*3)
    for key in ('original','strict'):
        call=a[key];check(call['home']==U and call['opening']==O)
        ans=[None]*12
        for i,dt,pose,pos in call['span']['breaks']:ans[i:]=[dt]*(12-i)
        errors=[i for i in range(12)if actual[i]!=ans[i]]
        check(errors==([8]if key=='original'else []))
        print(key,ans,'wrong indices',errors)
    print('Measured',actual,'centre',observed,'reads',arrivals)
if __name__=='__main__':main()
