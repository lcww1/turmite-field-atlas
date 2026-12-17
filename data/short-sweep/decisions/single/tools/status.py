"""A portable evidence audit. With --export also inspect every live object."""
import csv,sys,hashlib,io,json,zipfile,math
from pathlib import Path
from collections import Counter
assert __debug__
export='--export' in sys.argv
root=Path(__file__).resolve().parents[1]
E=root/'evidence'
src=root/'lean'
job=root.parent
logs=job/'work/logs'
dst=E/'modules.zip'
def digest(f):
    with open(f,'rb') as r:return hashlib.file_digest(r,'sha256').hexdigest()
if export:
    with zipfile.ZipFile(dst,'w',compression=zipfile.ZIP_DEFLATED) as z:
        for f in sorted(logs.glob('*.json')):
            d=json.loads(f.read_text())
            obj=job/'work/objects'/Path(d['module'].replace('.','/')+'.olean')
            assert digest(obj)==d['object_sha256'] and obj.stat().st_size==d['bytes']
            for s in ('.json','.build.log','.replay.log'):
                p=logs/(f.stem+s)
                z.write(p,p.name)
table={}
with zipfile.ZipFile(dst) as z:
    assert not z.testzip()
    for f in z.namelist():
        if not f.endswith('.json'):continue
        d=json.loads(z.read(f))
        tag=f[:-5]
        assert d['module']=='TurmiteLean.Highways.SingleRight.'+tag
        path=src/(d['module'].replace('.','/')+'.lean')
        assert digest(path)==d['source_sha256']
        for a in ('build','replay'):
            log=z.read(tag+'.'+a+'.log')
            assert hashlib.sha256(log).hexdigest()==d[a+'_log_sha256']
            if a=='replay':assert 'replaying '+d['module'] in log.decode().splitlines()
        table[tag]=d
def put(s,v):
    buf=io.StringIO()
    csv.writer(buf,lineterminator='\n').writerows(v)
    f=E/(s+'.csv')
    if export:f.write_bytes(buf.getvalue().encode())
    else:assert f.read_bytes()==buf.getvalue().encode()
base=list(csv.DictReader(open(root/'tools/remaining-low.csv')))
entries={int(r['n']):r for r in csv.DictReader(open(root/'tools/entrances.csv'))}
assert len(entries)==683 and len(base)==31
paths=[['n','moves','rights','period','dx','dy','first_path','first_pose','first_read','first_novelty','ray_checks']]
for r in base:
    n=int(r['n']);info=entries[n]
    head,on,turns,reads,history=(E/'paths'/f'{n}.proof').read_text().splitlines()
    word='L'*(n-2)+'RL'
    assert head.split()[:5]==[word]+[info[k] for k in ['step','period','dx','dy']]
    assert head.split()[6:9]==[info[k] for k in ['x','y','heading']]
    assert all(r[k]==info[k] for k in r)
    assert ''.join(word[int(v)] for v in reads.split())==turns
    assert turns.count('R')==42 and len(history)==len(turns)==int(r['period'])==56*n-52
    assert len(on.split())==5
    paths.append([n,*[info[k] for k in ['step','completed_rights','period','dx','dy']],*on.split()])
put('literal',paths)
rows=[['n','total_parts','replayed_parts','entry','joined','low_remaining','global_remaining','cpu_build','cpu_replay','cpu_per_million_rights','peak_rss_bytes','object_bytes']]
stages=[]
full=0
for n in [61,38,55,48,42]:
    stages.append(n)
    rights=int(entries[n]['completed_rights'])
    total=math.ceil(rights/983040)
    count=sum(f'Finite{n}.Part{k:03}' in table for k in range(total))
    entrance=f'Finite{n}.Entrance' in table
    joined=f'Checked{n}' in table
    prefix='After'+'x'.join(map(str,stages))
    if joined:
        assert total==count and entrance
        assert all(f'Finite{n}.Group{k:02}' in table for k in range(math.ceil(total/8)))
        full+=1
        assert full==len(stages)
    recs=[r for tag,r in table.items() if tag.startswith(f'Finite{n}.') or tag==f'Checked{n}' or (n==61 and tag=='Grouping')]
    build,replay=[sum(r[z]['cpu_s'] for r in recs) for z in ['build','replay']]
    peak=max((r[z]['peak_rss_bytes'] for r in recs for z in ['build','replay']),default=0)
    size=sum(r['bytes'] for r in recs)
    progress=prefix in table
    if progress:
        assert joined
        audit=(E/f'Audit{prefix}.log').read_text()
        assert 'sorryAx' not in audit and 'nativeEqTrue' not in audit and 'error:' not in audit
        assert all(f'Checked{i}.least' in audit for i in stages)
        assert all(f'{prefix}.{z}' in audit for z in ['low_spec','finite_iff','first_iff','least_first_iff','size'])
    rows.append([n,total,count,int(entrance),int(joined),31-full if progress else '',571-full if progress else '',round(build,4),round(replay,4),round(1e6*(build+replay)/rights,2) if joined else '',peak,size])
put('checked',rows)
print('Physical trajectories',len(paths)-1,'moves to entrances',sum(int(r[1]) for r in paths[1:]))
print('Modules',len(table),'joined',full,'progress',[a for a in table if a.startswith('After')])
for line in rows:print(*line,sep=',')
