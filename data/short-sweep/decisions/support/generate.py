"""Produce Lean obligations about the explicitly extracted affine candidates."""
from formula import *
def L(q):
    s=[]
    for term,var in zip(q,('','n','a','b','c')):
        if not term:continue
        if s:s.append(' + ' if term>0 else ' - ')
        elif term<0:s.append('-')
        s.append((str(abs(term)) if not var or abs(term)>1 else '')+('*' if var and abs(term)>1 else '')+var)
    return '('+(''.join(s) or '0')+')'
def activeTerms(cs):
    return ' ∧ '.join('0 < '+L(q) for q in cs) or 'True'
def generate(m):
    lim,it=template(m)
    low,high,idx=modes[m]
    args='(n a b c u : Int)'
    hyp='(dom : Allowed n a b c) (e : Envelope n a b c u)'
    def gap(i):return L(it[i][-1])
    def guards(i):
        j=idx.index(i)
        return activeTerms(conditions(m)[j])
    def pred(i):
        return '('+(guards(i)+' → ' if guards(i)!='True' else '')+gap(i)+' ≤ u)'
    rows=['import Std',f'namespace Split{m}',
          'set_option maxHeartbeats 1500000','set_option linter.unusedVariables false',
          'def Allowed (n a b c : Int) : Prop := 7 ≤ n ∧ '+' ∧ '.join(f'0 ≤ {v} ∧ {v} ≤ {L(u)}' for v,u in zip('abc',lim)),
          f'def Envelope {args} : Prop :=\n    '+' ∧\n    '.join(map(pred,idx)),'',
          f'theorem low {args} {hyp} : {L(low)} ≤ u := by',
          '  unfold Envelope at e','  omega',
          f'theorem upper (n a b c : Int) (dom : Allowed n a b c) : Envelope n a b c {L(high)} := by',
          '  unfold Envelope','  unfold Allowed at dom','  omega',
          f'theorem large (n u : Int) (hn : 7 ≤ n) : Allowed n '+' '.join(map(L,lim))+' ∧\n    (Envelope n '+' '.join(map(L,lim))+f' u ↔ {L(high)} ≤ u) := by',
          '  unfold Envelope Allowed','  omega']
    small='1 ((n-5)/2) ((n-4)/2)' if m==21 else '0 (n-5) 0'
    rows.extend([f'theorem small (n u : Int) (hn : 7 ≤ n) : Allowed n {small} ∧\n    (Envelope n {small} u ↔ {L(low)} ≤ u) := by','  unfold Envelope Allowed','  omega'])
    if m==21:rows.extend(['theorem tail (n u : Int) (hn : 690 ≤ n) : Allowed n 2 0 (n-6) ∧\n    (Envelope n 2 0 (n-6) u ↔ 36*n-68 ≤ u) := by','  unfold Envelope Allowed','  omega'])
    for i in idx:
        _,_,_,l,r,h,rank,g=it[i]
        rows.extend([f'theorem witness{i} (n a b c : Int) (dom : Allowed n a b c) (enable : {guards(i)}) :',
                      f'    0 < {L(l)} ∧ 0 < {L(r)} ∧ {L(h)} = 0 ∧',
                      '    ('+' ∨ '.join(f'({j}*n < {L(rank)} ∧ {L(rank)} < {j+1}*n)' for j in range(4))+') := by','  unfold Allowed at dom','  omega'])
    for j,(_,_,_,l,r,h,rank,g) in enumerate(it):
        rows.extend([f'theorem candidate{j} {args} {hyp}',
                     f'    (left : 0 < {L(l)}) (right : 0 < {L(r)}) (skip : {L(h)} = 0) : {L(g)} ≤ u := by',
                     '  unfold Allowed at dom','  unfold Envelope at e','  omega'])
    rows.append(f'end Split{m}')
    Path('proofs/Split'+str(m)+'.lean').write_text('\n'.join(rows)+'\n')
if __name__=='__main__':
    for m in modes:generate(m)

