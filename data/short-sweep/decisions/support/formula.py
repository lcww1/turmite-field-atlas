"""Exact memory formula for the two single-right split constructions.
m denotes the number of right turns in a half-cycle, 21 or 29.
All inputs in this file use palette length n, including the final L.
"""
from linear import *
from gap import calc
import json
Z=asf(0)
modes={21:(32*N-28,48*N-60,[162,172,32,28,16,1,0,44]),29:(44*N-32,52*N-72,[204,225,66,294,283,76])}
def conditions(m):
    # Positive terms in each sub-list are required in order to keep that row.
    if m==21:return [[],[],[A-N+3],[C,N-6-C],[1-A],[N-4-B],[B],[C,N-6-C]]
    return [[],[],[],[B],[N-4-B],[]]
def D(m,n,a,b,c):
    if m==21:
        q=[40*n-68-8*(b+c),24*n+12+8*(b+c)]
        if a==n-2:q.append(36*n+12-4*a+8*(b+c))
        if 0<c<n-6:q.extend([20*n+4+8*(a+b),36*n-44-8*(a+b)])
        if a==0:q.append(48*n-60+4*a-8*(b+c))
        if b<n-4:q.append(28*n-4-8*a+8*c)
        if b>0:q.append(28*n-36+8*a-8*c)
    elif m==29:
        q=[52*n-72-8*(a+b),36*n+8*(a+b),48*n-56-8*(b+c),32*n-8+8*(b+c)]
        if b>0:q.append(40*n-16+8*a-8*c)
        if b<n-4:q.append(40*n-40-8*a+8*c)
    else:raise ValueError(m)
    return max(q)
def positivity(cs):
    return 'true' if not cs else '(and '+' '.join('(> '+z.text()+' 0)' for z in cs)+')'
def querylist(m):
    lo,hi,ids=modes[m]
    limits,items=template(m)
    common='\n'.join(query(m,'range',lo).splitlines()[:9])+'\n(declare-const x Int)\n'
    h=common
    brief=[(items[i],positivity(cond)) for i,cond in zip(ids,conditions(m))]
    yield 'ranks',query(m,'range',lo)
    for i,((z,c),index) in enumerate(zip(brief,ids)):
        yield f'slot-{index}',common+'(assert (not (= '+c+' '+active(z)+')))\n(check-sat)\n'
        h+='(assert (=> '+c+' (>= x '+z[-1].text()+')))\n'
    # D can be certified even with a relaxation: consider ALL consecutive reads.
    # Each interior repetition in a group consists of a four-step square.
    tests=['(> 4 x)']
    for seg in items:
        _,_,_,u,v,mid,_,g=seg
        tests.append(f'(and (> {u.text()} 0) (> {v.text()} 0) (= {mid.text()} 0) (> {g.text()} x))')
    yield 'covers', h+'(assert (or '+' '.join(tests)+'))\n(check-sat)\n'
    yield 'minimum',h+f'(assert (< x {lo.text()}))\n(check-sat)\n'
    yield 'maximum',query(m,'max',hi)
    opt='(and (= a 1) (= (+ b c) (- n 5)) (<= (- n 6) (* 2 b)) (<= (* 2 b) (- n 5)))' if m==21 else '(and (= a 0) (= b (- n 5)) (= c 0))'
    yield 'minimum-attained',query(m,'max',lo).replace('(check-sat)','(assert '+opt+')\n(check-sat)')
    yield 'maximum-attained',query(m,'min',hi,limits)
def domain(m,n):
    return (n-2,n-4,n-6) if m==21 else (n-5,n-4,n-2)
def run():
    o=Path('proofs')
    o.mkdir(exist_ok=True)
    for m in modes:
        for key,text in querylist(m):
            res=launch2(o/f'{m}-{key}.smt2',text)
            assert res=='unsat',(m,key,res)
        lim,items=template(m)
        with (o/f'transitions{m}.csv').open('w',newline='') as out:
            wr=csv.writer(out,lineterminator='\n')
            wr.writerow(['candidate','lane','from','to','left_count','right_count','between','later_rank','lag'])
            for j,row in enumerate(items):wr.writerow([j,*row])
        print(m,len(items),'boundaries, all checks pass',flush=True)
def launch2(path,text):
    path.write_text(text)
    return subprocess.check_output(['z3',str(path)],text=True,timeout=90).strip()
if __name__=='__main__':run()
