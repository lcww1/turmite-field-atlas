"""Reconcile the complementary continuations. Run from forks/."""
from pathlib import Path
from projection import project
from polygon import prepare,rot
import csv,json,collections,hashlib
assert __debug__
def read(p):return list(csv.DictReader(open(p)))
root=Path('../selection')
tests={r['word']:r for r in read(root/'analysis'/'late.csv')}
proofs={r['rule']:r for r in read('output/proved.csv')}
assert len(tests)==6 and len(proofs)==5
display={}
with open('output/replay.csv','w') as f,open('output/probes.csv','w') as v:
    out=csv.writer(f,lineterminator='\n')
    out.writerow(['word','new_word','at','through','x','y','h','area','candidates','batch41','batch42','batch43','poses_checked','decision','rate'])
    probe=csv.writer(v,lineterminator='\n')
    probe.writerow(['word','clock','p','dx','dy','batch','recorded'])
    for w,r in tests.items():
        s=r['new_word']
        path=Path('output/paths/'+w+'.csv')
        data=read(path)
        pre=data[0];final=data[-1]
        def pose(row):return tuple(int(row[z]) for z in ['x','y','h'])
        assert pre['event']=='switch' and int(pre['t'])==int(r['locked'])-1 and pose(pre)==pose(r)
        assert final['event']=='end' and final['t']==r['stop'] and r['outcome']=='finite'
        expected={}
        rejected=collections.Counter()
        seen=[]
        for row in data:
            ev=row['event']
            if ev in ['pose','test','end']:expected[int(row['t'])]=pose(row)
            if ev!='test':continue
            key=[int(row[z]) for z in ['t','p','dx','dy']]
            k,p,dx,dy=key
            seen.append(key)
            result=int(row['code'])
            recorded=int((root/'late'/f'{w}.{k}.rejected').read_text())
            assert result in [41,42,43] and recorded in [41,42,43]
            if result!=recorded:
                assert p<=20 and recorded==43 and s.startswith('LLRLRRLLL')
            probe.writerow([w,*key,result,recorded])
            rejected[result]+=1
        assert seen==[list(map(int,l.split()[1:])) for l in (root/'late'/f'{w}.txt').read_text().splitlines() if l.startswith('candidate ')]
        count=0;rate=''
        if s in proofs:
            ex=json.loads((Path('output/long' if s=='LLRLRRLLLRLRRRRRRRLLR' else 'output/polygons')/(s+'.json')).read_text())
            assert (ex['original'],ex['edit'],ex['colour'])==(w,int(r['locked'])-1,int(r['colour']))
            for t,p,ref in project(ex,expected):
                assert p==ref,(w,t,p,ref)
                count+=1
            assert count==sum(t>=ex["first"][0] for t in expected) and count>0
            forms=prepare(ex)[0]
            def frame(pt):
                for _ in range(ex['north_in_frame']):pt=rot(pt)
                return pt
            triangles=sorted({(frame(g.r),frame(g.s)) for g in forms if not g.fixed})
            rate=proofs[s]['limit']
            display[w]=dict(triangles=triangles,rate=rate)
        else:display[w]=dict(samples=[pose(p)[:2] for p in data if p['event'] in ['pose','end']],area=int(final['area']))
        out.writerow([w,s,pre['t'],final['t'],*pose(final),final['area'],len(seen),rejected[41],rejected[42],rejected[43],count,'expanding' if rate else 'open',rate])
Path('output/display.json').write_text(json.dumps(display,indent=2)+'\n')
