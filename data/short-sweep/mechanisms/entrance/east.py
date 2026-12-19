"""Try to *construct* walks on U B V K under free returns, staying in the forced prefix."""
from filter import *
import json
def solve(n,arr):
    wanted=''
    for inlet,_,o in arr:
        if inlet in 'FGH':wanted+=inlet
        elif not wanted.endswith('.'):wanted+='.'
        after={(0,-5,2):'u',(1,-4,2):'v'}.get(o,'.')
        if after!='.':wanted+=after
        elif not wanted.endswith('.'):wanted+='.'
    wanted+='H' # the very last arrival at the short target
    cap=6*n-3
    # Label with a capital letter for a free exterior departure site.
    @lru_cache(None)
    def search(j,p,u,b,v,k):
        if j==len(wanted):return '' if p=='H' else None
        label=wanted[j]
        if p in 'FGH':
            return search(j+1,'.',u,b,v,k) if p==label and j+1<len(wanted) else ('' if p==label and j+1==len(wanted) else None)
        if p=='.':
            if label=='.':return search(j+1,'.',u,b,v,k)
            if label in 'uv':
                z=search(j+1,label,u,b,v,k)
                return None if z is None else label+z
            for letter in ['U','K','B']:
                r=search(j,letter,u,b,v,k)
                if r is not None:return letter+r
            return None
        i=2 if p=='w' else 'UBVK'.index(p.upper())
        counts=[u,b,v,k]
        if counts[i]>=cap:return None
        right=counts[i]%n==n-2
        counts[i]+=1
        # u from G south, U from below. b from U east, B from east.
        # v south, w north, k east, K west.
        nextp={'u':'bF','U':'Fb','b':'w.','B':'.w','v':'kG','w':'Gk','k':'H.','K':'.H'}[p][right] if p!='w' else ('k' if right else 'G')
        return search(j,nextp,*counts)
    result=search(0,'.',0,0,0,0)
    return wanted,result

if __name__=='__main__':
    for r in csv.DictReader(open('repairs.csv')):
        if r['example']:
            n=int(r['n'])
            hist,arr=boundary.simulate(n,r['example'])
            assert hist==returns.approach.history(n,(0,0,0))
            s,contacts=solve(n,arr)
            print(n,r['bits'],s,contacts,flush=True)
