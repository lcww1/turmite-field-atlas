"""Certify the walk whose initial disordered phase lasts over 700 million steps."""
from verify_poly import *
import subprocess as sp
import csv
assert __debug__
orig='LLRLRRLLLRLRRRRLRRLLR'
r=next(r for r in csv.DictReader(open('../selection/analysis/boundary.csv')) if r['word']==orig)
w=r['new_word']
edit=int(r['locked'])-1
col=int(r['colour'])
name=w+'.json'
cert=Path('output/long')/name
if '--search' in sys.argv:
    from large import mine
    sp.run(['work/extract',w,'0','2100',orig,str(edit),'700000000'],check=True)
    result=mine(w,0,orig,edit,col,700000000)
    assert result[:2]==(1080,24)
    ex=json.loads((Path('work/poly2')/name).read_text())
    forms,blocks,fixed,added=prepare(ex)
    opts=candidates(forms)
    for T in [1500,2000,2500,3000,4000,6000,8000,10000,12000]:
        zones=search(forms,T,opts)
        if zones:
            ex.update(zones=zones,radius=T,final_block=max(g.last(T) for g in forms))
            cert.write_text(json.dumps(ex,separators=(',',':'))+'\n')
            break
    else:raise AssertionError('no finite reduction')
ex=json.loads(cert.read_text())
assert ex['word']==w and ex['original']==orig and ex['colour']==col and ex['edit']==edit
assert set(w)==set(orig)==set('LR') and len(orig)==len(w)==21
assert type(ex['north_in_frame']) is int and ex['north_in_frame'] in range(4)
assert all(type(i) is int for i in ex['first']+ex['delta']+[ex['radius'],ex['final_block']])
assert len(ex['first'])==4 and len(ex['delta'])==2
assert all(type(s) is str for row in ex['rows'] for s in row)
forms,blocks,fixed,added=prepare(ex)
T=ex['radius']
check_cover(forms,T,ex['zones'])
last=max(g.last(T) for g in forms)
assert last==ex['final_block'] and last>=0
shift=max(max(abs(x),abs(y)) for *_,x,y in ex['zones'])
area=union(forms)
assert area>0 and area==union([g for g in forms if not g.fixed and g.classes==g.den])
print('Exact exterior, radius',T,'last',last,'shift',shift,'blocks',len(blocks),'target rate',2*area/added,flush=True)
with sp.Popen(['work/whole'],stdin=sp.PIPE,stdout=sp.PIPE,text=True) as proc:
    p=proc.stdin
    print(T,last,21,orig,w,edit,col,*ex['first'],ex['north_in_frame'],shift,file=p)
    print(len(blocks),file=p)
    for (x,y),target,pts in blocks:
        a,b=(target[0]-x,target[1]-y) if target else (0,0)
        print(x,y,a,b,int(bool(target)),len(pts),file=p)
        for i,j,c in pts:print(i,j,c,file=p)
    p.close()
    out=proc.stdout.read()
    assert proc.wait()==0
    checks=int(out);assert checks>0
line=[w,ex['north_in_frame'],*ex['first'],*ex['delta'],fixed,added,len(forms),T,last,checks,len(ex['zones']),str(area),str(2*area/added)]
print(*line,sep=',')
rows=Path('output/early.csv').read_text().splitlines()
assert len(rows)==5
Path('output/proved.csv').write_text('\n'.join(rows)+ '\n'+','.join(map(str,line))+'\n')
