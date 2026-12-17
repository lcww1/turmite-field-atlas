"""Check overlapping columns and score all locked predictions separately."""
from pathlib import Path
import csv,sys,gzip,hashlib,json,math,collections,os

work=Path(sys.argv[1]);prior=Path(sys.argv[2]);dest=Path(sys.argv[3])
def rows(path):
 with path.open() as f:return list(csv.DictReader(f))
def score(tag,data,checks):
 print(tag,len(data),'intervals')
 stats={}
 for test,fn in checks.items():
  misses=[(r['x'],fn(r)) for r in data if fn(r)!=0]
  print(' ',test,len(misses),misses[:1])
  stats[test]=dict(failures=len(misses),first=(misses[0] if misses else None))
 return stats
def read(name):
 return [{k:int(v) for k,v in r.items()} for r in rows(work/name)]
def store(s):
 with (dest/(s+'.gz')).open('wb') as f:f.write(gzip.compress((work/s).read_bytes(),compresslevel=6,mtime=0))
r={}
for code in ('19','20'):
 name='edge'+code
 if '--recorded' not in sys.argv:assert (work/(name+'.csv')).read_bytes()==(work/('blank'+code+'.csv')).read_bytes()
 for k in ('.csv','-stats.csv','.bin'):store(name+k)
priorfile=prior/'output/entries.csv.gz'
assert gzip.decompress(priorfile.read_bytes())==(work/'edge19.csv').read_bytes()[:len(gzip.decompress(priorfile.read_bytes()))]
C=read('edge20.csv')
Cstat=read('edge20-stats.csv')
assert len(C)==4000
sample=[]
for k,e in enumerate(C[190::78]):
 assert e['column']==191+78*k and e['start_y']==-196-78*k and e['heading']==1
 assert e['clock']==608405+366272*k+136968*k*(k-1)//2
 assert e['visited']==40239+38350*k+7098*k*(k-1)
 sample.append(e)
print('20 control block starts',len(sample),'last',sample[-1])
r['control']=dict(first=sample[0],last=sample[-1],records=len(sample))
entries=read('edge19.csv')
D=read('edge19-stats.csv')
assert len(entries)==len(D)==60000
for i in range(1,60000):
 a,b=entries[i-1],entries[i]
 assert a['column']==D[i]['x']==i and b['column']==i+1
 assert D[i]['steps']==b['clock']-a['clock'] and D[i]['gain']==b['visited']-a['visited']
 D[i].update(y=b['start_y'],h=b['heading'],area=b['visited'])
print('last',entries[-1])
r['endpoint']=entries[-1]
def area(i):
 m=i-123;return 29797+m*(i+122)-21*((m+1)//2)-28*(m//2)
primary={
 'latitude':lambda d:d['y']+d['x']+1-41,
 'heading':lambda d:d['h']-1,
 'gain':lambda d:d['gain']-2*d['x']+28-7*(d['x']%2),
 'area':lambda d:d['area']-area(d['x']+1),
 'lower':lambda d:min(0,d['steps']-8*d['gain']),
 'upper':lambda d:max(0,d['steps']-14*d['gain'])}
r['primary']=score('held-out',D[30000:],primary)
for func in [min,max]:
 b=func(D[30000:],key=lambda a:a['steps']/a['gain'])
 value=dict(x=b['x'],steps=b['steps'],gain=b['gain'],ratio=b['steps']/b['gain'])
 r[func.__name__]=value
 print('  ratio',value)
secondary={
 'north':lambda d:d['ymax']-d['x']+69,
 'south':lambda d:d['ymin']+d['x']-8,
 'peak':lambda d:d['peak_t']-8*d['x']+197-12*(d['x']%2),
 'low':lambda d:d['steps']-d['low_t']-157-8*(d['x']%2),
 'front':lambda d:d['front_fresh']-2*d['x']+129,
 'front_steps':lambda d:d['front_steps']-3*d['x']+194-5*(d['x']%2),
 'deepest':lambda d:d['x']-d['fxmin']-40-3*(d['x']%2),
 'fresh_low':lambda d:d['fymin']-d['ymin'],
 'fresh_peak':lambda d:d['fymax']-d['ymax'],
 'last':lambda d:d['steps']-d['last_fresh']-1,
 'other':lambda d:d['gain']-d['front_fresh']-101-7*(d['x']%2)}
r['edge']=score('secondary',D[3000:],secondary)
if len(sys.argv)>4:
 M=read('monitor.csv')
 assert len(M)==59860 and all(row['x']==140+j for j,row in enumerate(M))
 store('monitor.csv')
 r['middle']=score('interior',M[513-140:],dict(lead=lambda d:d['front_bad'],bottom=lambda d:d['tail_bad'],inside=lambda d:max(0,d['rightmost_delta']+4),contacts=lambda d:d['contact_mismatches'],triple=lambda d:1-d['triple_ok'],new=lambda d:d['new_sites']-3))
 r['gates']=score('six-phase',M[3000-140:],dict(top=lambda d:d['lead_bad'],bottom=lambda d:d['bottom_bad'],gate_in=lambda d:d['entry_failed'],gate_out=lambda d:d['exit_failed'],right=lambda d:min(0,d['side_margin']),north=lambda d:min(0,d['top_margin']),south=lambda d:min(0,d['base_margin']),new=lambda d:d['discoveries']))
 for k in ['top_margin','base_margin','side_margin','max_label','triple_offset']:
  a=collections.Counter(row[k] for row in M);print(k,len(a),a.most_common(8))
  r[k]=dict(a)
(dest/'results.json').write_text(json.dumps(r,indent=2)+'\n')

