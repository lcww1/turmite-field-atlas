"""Verify the inherited outer counts and the exact restart independently
of the transient worker directories used to assemble the results."""
from prepare import *
from conditional import test

def check():
    a=mask()
    need("".join(f"{x} {y} {m}\n"for(x,y),m in sorted(a.items()))==(I/"watch.txt").read_text())
    records0=[r for r in records("report/raw/walk")if r["kind"]in ("I","C")]
    endpoint=records0[-1]
    state=Path("report/resume/thirty-nine-trillion")
    expected=[endpoint[k]for k in 't side x y h west east south north visited'.split()]+[0,endpoint["len"]]
    need(list(map(int,state.with_suffix(".head").read_text().split()))==expected)
    with endpoint['src'].open('rb')as f:
        f.seek(endpoint['off']);need(f.read(endpoint['len'])==state.with_suffix('.bin').read_bytes())
    start=board(seed());end=board(endpoint)
    need(endpoint['t']==39*10**12 and pose(records0[0])==(2,0,2))
    need(cuts(R,records0[0])[0]==records0[0]['t']-8)
    a=read("report/reference/western33.csv")
    b=read("report/reference/western37.csv")
    c=read("report/data/western.csv")
    for i,j,k in zip(a,b,c,strict=True):
        p=int(k['x']),int(k['y'])
        need(all((int(v['x']),int(v['y']))==p for v in (i,j)))
        need(i['end']==j['start'] and j['end']==k['start'])
        need(int(k['start'])==start[p]%10 and int(k['end'])==end[p]%10)
        need(int(k['departures'])==end[p]-start[p])
    f0=board(records0[0]);points={(r['x'],r['y'])for r in test(f0)[1]}
    need(len(points)==720 and all(f0.get(p,0)==end.get(p,0)for p in points))
    need(len(records0)==101)
    for r in records0:
        need(all(test(board(r))[0].values()))
    print("Checked outer strips, conditional path and exact restart.")
if __name__=="__main__":check()
