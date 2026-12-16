"""Collect physical samples, preserving stops, certify rather than assume shape."""
from pathlib import Path
import math,io,csv,gzip,subprocess,sys,collections
import numpy as np
from outline import epsilon
T=10**8
keys='rule k state moment p dx dy t area width height x y d l r b u'.split()
def read(path):
    with (gzip.open(path,'rt') if str(path).endswith('.gz') else open(path)) as f:return list(csv.DictReader(f))
def write(path,rows):
    with (gzip.open(path,'wt') if str(path).endswith('.gz') else open(path,'w')) as f:
        v=csv.DictWriter(f,list(rows[0]),lineterminator='\n')
        v.writeheader();v.writerows(rows)
def event(slope,fill):return int(not .5<=slope<=.85 or fill<.55)
def lines(folder,w):
    items=[]
    for line in (folder/(w+'.log')).read_text().splitlines():
        row=dict(zip(keys,line.split(),strict=True))
        assert row['rule']==w
        v={k:(int(u) if k not in ('rule','state','moment') else float(u) if k=='moment' else u)for k,u in row.items()}
        t,a,k=v['t'],v['area'],v['k']
        assert 0<a<=t+1 and (v['width'],v['height'])==(v['r']-v['l']+1,v['u']-v['b']+1)
        assert v['l']<=v['x']<=v['r'] and v['b']<=v['y']<=v['u'] and 0<=v['d']<4
        assert (k==-18 or t==round(T*2**(k/8)) or (k==-17 and t==10**7) or v['state'] in ('highway','censor'))
        v['eps4']='';v['fill']=a/(v['width']*v['height'])
        assert v['fill']<=1
        if v['state']=='boundary':
            buf=subprocess.check_output(['work/frontier64',w,folder/(w+'.'+str(t)+'.snap')])
            header,body=buf.split(b'\n',1)
            clock,area,moment=header.split()
            assert int(clock)==t and int(area)==a and abs(float(moment)-v['moment'])<1e-8
            v['eps4']=epsilon(np.loadtxt(io.BytesIO(body)))
            v['state']='square' if v['eps4']>=.1 else 'compact'
        assert (v['p']>0)==(v['state']=='highway')
        items.append(v)
    return items
def panel(stage):
    isbase=stage=='baseline';folder=Path('work')/stage
    cohorts=read('plans/panels.csv')
    if not isbase:
        ready={r['rule'] for r in read('output/baseline.csv') if r['panel']==stage and r['state']=='compact'}
        cohorts=[r for r in cohorts if r['rule'] in ready]
    rows=[];results=[]
    for rr in cohorts:
        w=rr['rule']
        samples=[] if isbase else lines(Path('work/baseline'),w)
        obs=lines(folder,w)
        for row in obs:
            k=row['k'];t=row['t'];a=row['area']
            assert k==len(samples)-18
            row.update(beta='',eighth='',warning='')
            if samples:
                prior=samples[-1]
                assert t>prior['t'] and prior['area']<=a<=prior['area']+t-prior['t']
                if k>=-15 and t==round(T*2**(k/8)):
                    row['eighth']=math.log(a/prior['area'])/math.log(t/prior['t'])
                    if k>=0:row['warning']=event(row['eighth'],row['fill'])
            if k>=-8 and t==round(T*2**(k/8)):
                row['beta']=math.log2(a/samples[-8]['area'])
            if k>=0 and k%8==0 and row['state'] not in ('highway','censor'):
                ok=.58<=row['beta']<=.76 and row['fill']>=.45 and row['state']!='square'
                assert ok==(row['state']=='compact')
            samples.append(row)
            rows.append(row)
        assert obs[-1]['state'] in ('highway','censor') or obs[-1]['k']==(0 if isbase else 32)
        results.append(dict(**{k:rr[k]for k in ['panel','cycle','phase']},**obs[-1]))
    write('output/'+stage+'.csv',results)
    write('output/'+stage+'-samples.csv.gz',rows)
    print(stage,collections.Counter((r['panel'],r['state'])for r in results))
if __name__=='__main__':
    assert __debug__
    panel(sys.argv[1])

