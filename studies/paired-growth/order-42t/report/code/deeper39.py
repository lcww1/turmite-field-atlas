"""Push the 103 exact inverse trajectories a further nine billion moves each."""
from windows39 import *
from concurrent.futures import ThreadPoolExecutor,as_completed
depth=10**10
cut=10**6
cols='test steps clock x y h colour balance'.split()
def inputs():
    fields=list(trips())
    for r in read(P/'reference/inverse38.csv'):
        i=int(r['index'])
        if i not in ED:continue
        u,t,z,g=certify(ED[i],fields)
        need((u,t,z)==tuple(map(int,[r['home'],r['end'],r['prior_turn']])))
        yield i,t,g
def execute(a):
    i,t,g=a
    short='--check'in sys.argv and '--deep'not in sys.argv
    limit=cut if short else depth
    line=subprocess.check_output(['work/peel38'],input=struct.pack('<20066Q',t,limit,*g)).decode().strip()
    result=dict(zip(cols,line.split(','),strict=True))
    if short:
        old=read(B/'inverse39.csv')
        z,=[r for r in old if int(r['index'])==i]
        need(result['test']=='open' and int(result['steps'])==limit)
        result={k:z[k]for k in cols}
    need(t-int(result['steps'])==int(result['clock']))
    if result['test']=='open':need(int(result['steps'])==depth)
    else:need(10**9<int(result['steps'])<=depth)
    return dict(index=i,start=t,**result)
def main():
    rows=[]
    with ThreadPoolExecutor(max_workers=3)as workers:
        for f in as_completed([workers.submit(execute,a) for a in inputs()]):
            r=f.result()
            print(r['index'],r['test'],r['steps'],r['clock'],flush=True)
            rows.append(r)
    need(len(rows)==len(ED))
    dump(B,'inverse39',sorted(rows,key=lambda r:r['index']))
    print(Counter(r['test']for r in rows))
if __name__=='__main__':main()
