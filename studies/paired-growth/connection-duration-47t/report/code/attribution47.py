"""For each original disagreement identify the precise index of the cutting site."""
from cohort47 import *
def checkfiles():
    import ast
    original=[];fixed=[]
    for j in range(1,101):
        for tag,dst in [('growth',original),('strict',fixed)]:
            f=P/f'forecasts/{tag}/{A+j*gap}.json'
            dst.extend(json.loads(f.read_bytes())['rows'])
    truth=parse(out/'duration47.csv');where=[]
    for a,b,z in zip(original,fixed,truth,strict=True):
        check(a['opening']==b['opening']==int(z['opening']))
        if not a['span']['supported']:continue
        def expand(c,n):
            ret=[None]*n
            for step,dt,p,k in c['span']['breaks']:ret[step:]=[(dt,p,k)]*(n-step)
            return ret
        first=expand(a,a['n']);nextone=expand(b,b['n']);profile=list(map(int,z['profile'].split()))
        for i,(old,new,q)in enumerate(zip(first,nextone,profile,strict=True)):
            if old[0]==q:continue
            where.append(dict(block=z['block'],opening=a['opening'],index=i,first_loss=q,old_delay=old[0],
                    old_departure=tuple(old[1]),changed_index=old[2],requested_index=i+int(z['stem']),
                    same=int(old[2]==i+int(z['stem'])),corrected=int(new[0]==q)))
    errors=parse(out/'boundaries47.csv')
    check([(r['opening'],r['index']) for r in where]==[(int(r['opening']),int(r['index']))for r in errors if r['initial']!=r['observed']])
    save('attribution',list(where[0]),where)
    print('Old errors by own index and corrected',Counter((r['same'],r['corrected'])for r in where))
if __name__=='__main__':checkfiles()
