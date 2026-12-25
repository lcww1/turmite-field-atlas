"""Reconstruct the northern change from its 10B block with the vector replay."""
from control36 import P,B,records,q,save,write,check,need
from junction import next_cases,SEEDS
from pathlib import Path
import subprocess,sys,csv
t=35090775948060
rows=list(records('report/raw/walk'))
a,b=[v for v in rows if v['t'] in (35090000000000,35100000000000)]
if check and '--vector' not in sys.argv:d=bytearray((B/'north36.bin').read_bytes())
else:
    arg=(' '.join(str(v[k])for v in (a,b)for k in ('t','off','x','y','h'))+f' {t} '+str(b['t'])+'\n')
    d=bytearray(subprocess.check_output(['work/independent',a['src']],input=arg.encode()))
    save('north36.bin',d)
need(len(d)==q.SIZE)
p=q.H;target=SEEDS[-1];out=[]
prior=q.loop(d,target)
need(len(prior)==12)
for j in range(q.SIZE*2):
    k=q.cells(p);need(k!=-1)
    val=d[k];d[k]=(val+1)%10
    if val in (0,4)and p[:2]in {r[:2]for r in prior}:
        after=q.loop(d,target)
        out.append(dict(clock=t+j,offset=j,pose=p,read=val,before=len(prior),after=len(after),
                         home_after=int(q.H in after)))
        prior=after
    p=q.step(p,val)
    if p==q.H:break
need(p==q.H)
end=q.digits(q.loadInterval(36));need(prior==q.loop(end,target))
write('north36',out);print(out,flush=True)
# Recompute all final ports and compare their lower bounds to the saved rows.
nextRows=next_cases(36*10**12,end)
need(list(csv.DictReader((B/'junction.csv').open()))==[{k:str(v)for k,v in r.items()}for r in nextRows])
