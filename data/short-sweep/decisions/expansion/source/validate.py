"""Independently simulate the eight explicit seeds and compare two endpoints to Golly."""
from pathlib import Path
import csv,sys,json,hashlib
if not __debug__:raise RuntimeError("enable assertions")

def periodic(row):
    d=json.loads(Path('inputs/polygons',row['source']+'.json').read_text())
    for n in range(2):
        reads=''.join(segment*(n if k%2 else 1) for pieces in d['rows'] for k,segment in enumerate(pieces))
        yield n,d['word'],reads

def run(row,bridge,dest):
    seed=json.loads(Path('seeds',row['name']+'.json').read_text())
    word=seed['rule'];cells={(x,y):c for x,y,c in seed['cells']}
    assert word==row['word'] and len(cells)==int(row['paint'])==len(seed['cells'])
    assert all(0<c<len(word) for c in cells.values())
    x=y=h=t=0
    assert seed['head']==[x,y,h,1] and seed['step']==t
    for n,source,reads in periodic(row):
        for a in reads:
            c=cells.get((x,y),0)
            assert word[c]==source[int(a,21)]
            cells[x,y]=(c+1)%len(word)
            h=(h+(1 if word[c]=='R' else 3))%4
            x+=(0,1,0,-1)[h];y+=(1,0,-1,0)[h]
            t+=1
        state=dict(seed,step=t,cells=sorted([i,j,a] for (i,j),a in cells.items() if a),head=[x,y,h,1])
        if bridge:
            report,other=bridge.run_golly(seed,t,dest/row['name'],f'step-{t}',monitor=False,golly_version='5.0')
            assert report['status']=='PASS',report
            assert bridge.canonical(other)==bridge.canonical(state)
        digest=hashlib.sha256(json.dumps(state,sort_keys=True,separators=(',',':')).encode()).hexdigest()
        print(row['name'],n,t,x,y,h,len(state['cells']),digest,sep=',',flush=True)

if __name__=='__main__':
    assert __debug__ and len(sys.argv) in (1,3)
    if len(sys.argv)==3:
        sys.path.insert(0,str(Path(sys.argv[1]).resolve()/'src'))
        import bridge
        dest=Path(sys.argv[2]).resolve()
        dest.mkdir(parents=True)
        assert bridge.DEFAULT_GOLLY_VERSION=='5.0'
    else:bridge=dest=None
    print('seed,last_block,step,x,y,heading,nonzero,sha256_compact_sorted_json',flush=True)
    for row in csv.DictReader(open('output/seeds.csv')):
        run(row,bridge,dest)
