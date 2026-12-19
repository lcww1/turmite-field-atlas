from pathlib import Path
import csv,json,gzip,sys
def extract(p):
    targets={x+j for x in [42377,66953,116105,86456,135608,61880,111032] for j in range(-2,3)}
    output={}
    with gzip.open(p/'breaktest/output/walk.csv.gz','rt') as f:
        for r in csv.DictReader(f):
            x=int(r['x'])
            if x not in targets:continue
            output[x]={k:int(v) for k,v in r.items() if k in ('x','t','area','reach','rights','virgin','gate_start','gate_end','first4_offset','upper_return','second_crossing')}
    return output
def split(r,s):
    x=r['x']
    a=8*x+[97,221,101,205,85,165][(x-140)%6]
    b=r['first4_offset'];c=r['upper_return'];d=r['second_crossing']
    assert 0<a<b<c<d<len(s)
    return s[:a],s[a:b],s[b:c],s[c:d],s[d:]
def get(f):
    return {int(k):v for k,v in json.loads(Path(f).read_text()).items()}
if __name__=='__main__':
    rows=extract(Path(sys.argv[1]))
    Path('selected.json').write_text(json.dumps(rows,indent=1)+'\n')
    for a,b in [(42377,66953),(66953,116105),(86455,135607),(86456,135608),(86457,135609)]:
        for x in [a,b]:
            r=rows[x]
            n=r['t']-rows[x-1]['t']
            print(x,n,r['rights'],r['reach'],tuple(map(len,split(r,bytes(n)))))
