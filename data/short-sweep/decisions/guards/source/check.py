"""Compare the scheduled path with the archived physical head samples."""
from pathlib import Path
import csv,json
from projection import project

def check(w,metadata):
    path=Path("output") / ("wide" if w=="LLRLRRLLLRLLLLLLRLRLL" else "polygons") / (w+".json")
    ex=json.loads(path.read_text())
    assert ex['word']==w
    expected={}
    for line in Path('inputs',w+'.log').read_text().splitlines():
        kind,*row=line.split()
        if kind=='read':
            t,area,width,height,x,y,h,*rest=map(int,row)
            assert t not in expected
            expected[t]=(x,y,h)
    stop=int(metadata['stop'])
    assert max(expected)==stop and (t,area)==(stop,int(metadata['area']))
    assert int(metadata['guard'])==int(metadata['result']=='guard')
    assert ex['north_in_frame'] in range(4)
    checks=project(ex,expected)
    early={t:expected[t] for t in expected if t<ex['first'][0]}
    if early:
        cells={}
        x=y=h=0
        for t in range(max(early)+1):
            if t in early:
                checks.append((t,(x,y,h),early[t]))
            old=cells.get((x,y),0)
            cells[x,y]=(old+1)%len(w)
            h=(h+(1 if w[old]=='R' else -1))%4
            x+=(0,1,0,-1)[h]
            y+=(1,0,-1,0)[h]
    assert len(expected)==len(checks) and set(t for t,_,_ in checks)==set(expected)
    for t,pose,reference in checks:
        assert pose==reference,(w,t,pose,reference)
    print(','.join(map(str,(w,metadata['group'],metadata['result'],stop,*expected[stop],len(checks),len(early)))),flush=True)

if __name__=='__main__':
    assert __debug__
    print('word,group,original_stop,clock,x,y,heading,poses,prelude')
    data={r['word']:r for r in csv.DictReader(open('inputs/starts.csv'))}
    for f in sorted(Path("output").glob("*/*.json"),key=lambda path:path.name):
        check(f.stem,data[f.stem])
