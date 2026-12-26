"""Enumerate all assignments on a short physical prefix, also for the opposite heading."""
import csv,sys,struct,gzip,hashlib
from pathlib import Path
sys.path.insert(0,'report/examples')
from routes43 import *
from collections import Counter
START=42*10**12
END=START+10**7
SELECT=[42000000038876,42000000128148,42000000324012,42000001444440,42000002229508]
def make():
    d=bytearray(x%10 for x,y in struct.iter_unpack('<QQ',Path('report/input/forty-two-trillion.bin').read_bytes()))
    p=(2,0,2);t=START
    while p!=H:p=step(d,p,True);t+=1
    first=t
    totals=Counter();witness=bytearray();cases=[];unique=Counter()
    while t<END:
        P,f,sw=trip(d);n=len(P);i=n//2-1
        if t+n>END:
            for v in P[:END-t]:p=step(d,v,True)
            break
        totals['trips']+=1
        if i in sw and i+1 in sw and 4<=len(sw)<=20:
            row,q=examine(d,9,(P,f,sw))
            totals['eligible']+=1
            totals['assignments']+=row['tested']
            totals['paired']+=row['paired']
            totals['multi']+=int(row['old']>=3)
            totals['multiple_minima']+=int(row['ways']>1)
            totals['gap']+=int(row['critical']<row['distance'])
            totals['no_critical']+=int(row['critical']==0<row['distance'])
            if t in SELECT:
                witness+=struct.pack('<Q20064s',t,d)
                _,opts,_,_=brute(P,d,f,sw,P[i])
                cases.append(dict(clock=t,**row,offsets=' '.join(str(j)for j in sw if j<i),
                     minimum_sets=' / '.join(' '.join(map(str,sorted(k)))for k in opts),
                     unavoidable=' '.join(map(str,sorted(q['critical'])))))
        d=f;t+=n
        if totals['trips']%100000==0:print('Progress',t,flush=True)
    need([c['clock']for c in cases]==SELECT)
    need(totals['trips']>700000)
    # Check the independent Ryzen pilot endpoint supplied in the archive.
    raw=Path('report/reference/pilot43.bin').read_bytes()
    need(len(raw)==321024)
    counts=list(struct.iter_unpack('<QQ',raw))
    need(sum(c for c,_ in counts)==END and d==bytes(c%10 for c,_ in counts))
    hdr=list(csv.DictReader(Path('report/reference/pilot43.csv').open()))[-1]
    need((int(hdr['x']),int(hdr['y']),int(hdr['h']))==p and int(hdr['last'])==t)
    totals.update(dict(first=first,last=t))
    print('Pilot',dict(totals))
    path=Path('report/examples/routes43.gz')
    if '--check' in sys.argv:need(decompress(path.read_bytes())==witness)
    else:path.write_bytes(gzip.compress(witness,mtime=0))
    for name,rows in [('controls',cases),('pilot',[dict(totals)])]:
        file=Path('report/data/'+name+'43.csv')
        if '--check' in sys.argv:
            need(list(csv.DictReader(file.open()))==[{k:str(v) for k,v in row.items()}for row in rows])
        else:
            with file.open('w',newline='')as out:
                w=csv.DictWriter(out,fieldnames=list(rows[0]),lineterminator='\n')
                w.writeheader();w.writerows(rows)

if __name__=='__main__':make()
