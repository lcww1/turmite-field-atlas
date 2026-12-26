"""Concise study tables and cross-checks. Run from the directory above report."""
import csv,sys,hashlib,struct,gzip
from pathlib import Path
from collections import defaultdict,Counter
P=Path('report');D=P/'data';F=P/'forecasts'
sys.path.insert(0,str(P/'examples'))
from prepare41 import cases
from approach41 import WATCH
def need(b):
    if not b:raise ValueError('study mismatch')
def read(p):
    with p.open()as f:return list(csv.DictReader(f))
def save(name,z):
    p=D/(name+'.csv')
    if '--check' in sys.argv:
        need(read(p)==[{k:str(v)for k,v in r.items()}for r in z])
    else:
        with p.open('w',newline='')as f:
            w=csv.DictWriter(f,fieldnames=z[0],lineterminator='\n')
            w.writeheader();w.writerows(z)
def combined(name,group,counts):
    data=read(D/(name+'.csv'))
    tab=defaultdict(Counter)
    for v in data:
        for key in [group(v),'all']:
            tab[key].update({k:int(v[k])for k in counts.split()})
    return [dict(group=g,**v)for g,v in tab.items()if g!='all']+[dict(group='all',**tab['all'])]
def material():
    data=read(D/'survey41.csv')
    totals=combined('survey41',lambda r:int(r['n']),'trips sole last internal separate valid lose gain unequal keep equalKeep')
    totals=sorted(totals[:-1],key=lambda r:r['group'])+totals[-1:]
    save('sizes41',totals)
    for z in totals:
        need(z['last']==z['internal']+z['separate']+z['valid'] and z['valid']==z['lose']+z['keep']+z['gain'])
    check=read(D/'checks.csv')
    need(len(check)==101)
    for j in range(100):
        part=[v for v in data if int(v['block'])==j]
        need(sum(int(v['trips'])for v in part)==int(check[j+1]['rank'])-int(check[j]['rank']))
        need(sum(int(v['trips'])*int(v['n'])for v in part)==int(check[j+1]['last_home'])-int(check[j]['last_home']))
        need(all(v['start']==check[j]['last_home']and v['end']==check[j+1]['last_home']for v in part))
    need(totals[-1]['trips']==int(check[-1]['rank']))
    print('All two-switch tests',totals[-1])
    print('Largest preservation with unequal lengths',max(z['group']for z in totals[:-1]if z['keep']>z['equalKeep']))
    tab=combined('multi41',lambda r:(r['block']+' / '+('two'if r['switches']=='2'else 'more')),
        'delayed mid original paired closed prepared altered misclass keep nontrivial')
    save('multiple41',tab)
    details=read(D/'arc41.csv')
    for k in ('paired','closed','prepared'):
        need(sum(int(r[k])for r in details)==sum(r[k]for r in tab if r['group'].endswith('more')))
    need(all(not int(r[k])for r in details for k in ('touchPaired','touchClosed','touchPrepared','changedOrder')))
    need(sum(int(r['paired'])for r in details)==48768923)
    need(sum(int(r['prepared'])for r in details)==491899)
    for z in tab[:-1]:print(z)
    multi=read(D/'multi41.csv')
    for j in ('0','50'):
        rows={r['n']:r for r in multi if r['block']==j and r['switches']=='2'}
        for r in data:
            if r['block']!=j or not int(r['last']):continue
            q=rows.pop(r['n'])
            need(q['delayed']==r['internal']and int(q['mid'])+int(q['delayed'])==int(r['last']))
            need(q['prepared']==r['valid']and q['keep']==r['keep']and int(q['nontrivial'])==int(r['keep'])-int(r['equalKeep']))
        need(not rows)
    x=[dict(zip('clock n m switches intermediate_home intermediate_other arc final_home detached identical_arc'.split(),q,strict=True))for q in cases()]
    for z in x:
        need(z['final_home']==z['m']and z['detached']==z['n']and z['arc']+1==z['n'])
    need([v['clock']for v in x[1:]]==sorted(int(r['first'])for r in multi if r['block']=='0'and int(r['switches'])>2 and int(r['first'])))
    save('examples41',x)
    f=bytes(c%10 for c,_ in struct.iter_unpack('<QQ',(P/'input/forty-trillion.bin').read_bytes()))
    need(f==gzip.decompress((P/'examples/seam41.gz').read_bytes()))
def eastern():
    out=[];counts=Counter();far=-100;gate=[];arrivals=[];key=[]
    with (P/'raw/walk.outer').open()as f:
        next(f)
        for l in f:
            t,x,y,h,c,_,u=map(int,l.split(','))
            if y<0 or x<35:continue
            far=max(x,far);counts[x]+=1
            if (x,y,h)==(35,2,1)and len(gate)<6:gate.append((t,c))
            if x>=45:
                out.append(dict(t=t,home=u,x=x,y=y,h=h,colour=c))
                if h==1 and x in (45,46,48):arrivals.append((t,x,y))
                if (x,y)in WATCH:key.append((t,x,y,h,c))
    need(far==45 and [(t,y)for t,x,y in arrivals]==[(40199405701741,6),(40199779393157,6),(40432554411609,0),(40432554412077,2),(40432554412081,0)]and not key)
    need([(r['y'],r['h'],r['colour'])for r in out]==[(6,1,6),(5,2,6),(6,1,7),(5,2,7),(0,1,8),(2,1,7),(1,2,5),(0,1,9)])
    save('strip41',out)
    events=read(P/'raw/walk.events')
    need(not events)
    gates=[r for r in read(P/'raw/walk.focus')if r['tag']=='gate'and int(r['departure'])]
    need(len(gates)==6 and not any(int(r['exit'])for r in gates))
    checks=read(D/'checks.csv')
    need(all(int(r['arc_steps'])==570 and int(r['arc_same'])and not int(r['perimeter_departures'])and not int(r['reverse_departures'])for r in checks))
    conditional=read(D/'conditional.csv')
    need(len(conditional)==101 and all(all(int(r[k])==1 for k in ['entry','finish','approach','reads','turns']) and int(r['writes_since_40T'])==0 for r in conditional))
    need([c for t,c in gate]==[5,6,7,8,9,0]and gate[-1][0]==40026476603417)
    a=read(D/'guard-openings.csv')[0]
    need(int(a['clock'])==gate[-1][0]and a['pose']=='(35, 2, 1)'and a['predicted_phase']==a['actual_phase'])
    print('First opening',a)
    print('Easternmost departure',far,'imposed-entry matches',len(arrivals),arrivals[:6],'sites',key[:10])
    save('east41',[dict(x=x,upper_departures=counts[x],eastbound=sum(1 for t,j,y in arrivals if x==j)if x in (45,46,48)else '')for x in range(35,max(48,far)+1)])
def timings():
    for name,flag,calls in [('timing41','ahead_in_sample','advance41'),('readtiming41','ahead','reads41')]:
        v=read(D/(name+'.csv'));p=F/(calls+'.jsonl')
        pre=(F/(calls+'.jsonl.prior')).read_bytes()
        need(p.read_bytes().startswith(pre))
        need(hashlib.sha256(pre).hexdigest()+'  work/'+calls+'.jsonl.prior' in (F/'prestart.txt').read_text())
        need(len(v)==len(p.read_bytes().splitlines()))
        print(name,'total',len(v),'held before launch',len(pre.splitlines()),'ahead of sample',sum(int(r[flag])for r in v))
if __name__=='__main__':
    material();eastern();timings()
