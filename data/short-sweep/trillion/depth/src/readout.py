"""Final analysis. Only pairs with all 73 exact clocks enter fitted comparisons."""
import csv, math, statistics as st, subprocess, io, sys, hashlib, json
from pathlib import Path
from collections import Counter,defaultdict
import numpy as np

def beta(p):
    assert len(p)==9 and p[-1][0]==10*p[0][0]
    x=[math.log(r[0]) for r in p]
    y=[math.log(r[1]) for r in p]
    return st.linear_regression(x,y).slope

def frontier(w,filename,terminal):
    raw=subprocess.check_output(['build/frontier',w,filename])
    head,points=raw.split(b'\n',1)
    t,n,c=head.split()
    assert [int(t),int(n)]==terminal[:2]
    if not points: return float(c),None,None
    xy=np.loadtxt(io.BytesIO(points))
    x,y=(xy-xy.mean(axis=0)).T
    radius=np.hypot(x,y)
    theta=np.arctan2(y,x)
    filt=radius>0
    f=np.column_stack([np.ones(len(x))]+[v(k*theta) for k in range(1,9) for v in (np.cos,np.sin)])[filt]
    gram=f.T@f+np.diag([0]+[len(x)*5e-7]*16)
    score=np.linalg.solve(gram,f.T@radius[filt])
    return float(c),len(x),math.hypot(score[7],score[8])/radius.mean()

def summary(rows):
    families=defaultdict(list)
    for r in rows:families[r['orbit']].append(r)
    def scores(rr,col,unit):
        if unit=='word':return [a[col] for a in rr]
        return [st.mean(a[col] for a in rr if a['orbit']==k) for k in sorted({a['orbit'] for a in rr})]
    for unit in ('word','cycle'):
        for col in ('prior_excess','excess','delta'):
            a=scores(rows,col,unit)
            if not a:continue
            loo=[st.mean(scores([r for r in rows if r['orbit']!=k],col,unit)) for k in families] if len(families)>1 else []
            se=st.stdev(a)/math.sqrt(len(a)) if len(a)>1 else None
            mu=st.mean(a)
            yield dict(unit=unit,quantity=col,n=len(a),mean=mu,se=se,positive=sum(x>0 for x in a),
                       lo_omit_cycle=min(loo,default=None),hi_omit_cycle=max(loo,default=None),
                       above_plus_2se=mu>2*se if se is not None else None,below_minus_2se=mu< -2*se if se is not None else None)

def write(path,rows):
    with path.open('w') as f:
        if rows:
            a=csv.DictWriter(f,fieldnames=rows[0].keys(),lineterminator='\n');a.writeheader();a.writerows(rows)

def main(root):
    words=list(csv.DictReader((root/'fixed95.csv').open()))
    assert len(words)==len({a['rule'] for a in words})==95 and len({a['orbit'] for a in words})==22
    pairs=[];results=[];old=[]
    for a in words:
        w=a['rule']
        clocks=[list(map(int,l.split())) for l in (root/'anchors'/w).read_text().splitlines()]
        prev=beta(clocks[56:65])
        old.append(dict(**a,prior_excess=prev-2/3))
        if '--baseline' in sys.argv:continue
        f=root/'records'/w
        p=[list(map(int,l.split())) for l in f.with_suffix('.samples').read_text().splitlines()]
        assert len(p)<=73 and all(v[0]==q[0] and (not q[1] or v[:6]==q) for v,q in zip(p,clocks))
        lines=f.with_suffix('.done').read_text().splitlines()
        status,*rest=lines[0].split();end=list(map(int,rest))
        assert status in ('complete','verified_highway','cell_guard','grid_guard')
        assert end[0]>=p[-1][0]
        checkpoint=Path('work/live')/(w+'.zstblocks')
        circ,outer,eps=frontier(w,checkpoint,end)
        with checkpoint.open('rb') as b:sha=hashlib.file_digest(b,'sha256').hexdigest()
        fill=end[1]/(end[2]*end[3])
        results.append(dict(**a,status=status,moves=end[0],visited=end[1],width=end[2],height=end[3],fill=fill,
                            last_sample=p[-1][0],matches=min(len(p),65),circ4=circ,outer=outer,eps4=eps,
                            highway_period_east_north=lines[1] if status=='verified_highway' else '',checkpoint_sha256=sha))
        if status!='complete':continue
        assert end==p[-1] and len(p)==73 and end[0]==10**12 and float(lines[1])==circ
        new=beta(p[64:])
        screen=.58<=new<=.76 and fill>=.45
        label=('confined' if new<.4 else
               'shape unresolved' if eps is None and fill>=.90 and circ<2 else
               'square' if eps is not None and eps>=.10 and fill>=.90 and circ<2 else
               ('filler' if fill>=.90 else 'sprawl') if new>.76 else 'compact' if screen else 'other')
        pairs.append(dict(**a,prior_beta=prev,beta=new,prior_excess=prev-2/3,excess=new-2/3,delta=new-prev,
                       crosses_two_thirds=(new>2/3)!=(prev>2/3),passes_screen=screen,shape_aware=label))
    assert round(st.mean(r['prior_excess'] for r in old),4)==.0057 and sum(r['prior_excess']>0 for r in old)==73
    if '--baseline' in sys.argv:
        for r in old:r.update(excess=r['prior_excess'],delta=0)
        for a in summary(old):
            if a['quantity']=='prior_excess':print(a)
        return
    estimates=list(summary(pairs))
    write(root/'endpoints.csv',results);write(root/'fits.csv',pairs);write(root/'estimates.csv',estimates)
    report=['# Fixed 95 at one trillion moves','',
        f"{len(pairs)}/95 complete, {len({r['orbit'] for r in pairs})}/22 families represented. "+('Full comparison.' if len(pairs)==95 else 'Paired finishers only. See endpoints.csv for attrition.'),
        '',str(dict(Counter(a['status'] for a in results))), '',
        'All 65 old samples were checked for each finisher. The fit uses nine samples per decade with both ends included. Excess is relative to 2/3. Delta compares the later slope with the earlier one. Standard errors describe dispersion in this selected set.', '',
        '| Weight | Quantity | n | Mean | SE | Positive | Omit one cycle, range |','|---|---|---:|---:|---:|---:|---:|']
    def fmt(x):return '–' if x is None else f'{x:+.7f}'
    for a in estimates:
        report.append(f"| {a['unit']} | {a['quantity']} | {a['n']} | {fmt(a['mean'])} | {fmt(a['se'])} | {a['positive']} | {fmt(a['lo_omit_cycle'])} to {fmt(a['hi_omit_cycle'])} |")
    def names(k):return ', '.join(r['rule'] for r in pairs if k(r)) or 'none'
    report+=['','Crossed 2/3 upwards — '+names(lambda a:a['crosses_two_thirds'] and a['excess']>0),
             '', 'Crossed 2/3 downwards — '+names(lambda a:a['crosses_two_thirds'] and a['excess']<=0),
             '', 'Outside the fixed screen — '+names(lambda a:not a['passes_screen']),
             '', 'Shape-aware departures from compact — '+names(lambda a:a['shape_aware']!='compact'),
             '', 'Terminated early — '+(', '.join(a['rule']+' ('+a['status']+')' for a in results if a['status']!='complete') or 'none')]
    (root/'RESULTS.md').write_text('\n'.join(report)+'\n')
    print('\n'.join(report))

if __name__=='__main__':main(Path('depth'))
