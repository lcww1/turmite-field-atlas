"""Cross-check formula clocks against physical runs and the held-out columns."""
from projection import project
from pathlib import Path
import gzip, csv, json, sys

if not __debug__: raise RuntimeError("Enable assertions")


def matched(root):
    count=0
    for f in sorted(Path("output/polygons").glob("*.json")):
        w=f.stem
        def observations(path):
            data={}
            for s in path.read_text().splitlines():
                kind,*row=s.split()
                if kind=="read":
                    t,n,b,h,x,y,d,*_=map(int,row)
                    data[t]=(x,y,d)
            return data
        req=observations(root/f"{w}.log")
        if (root/f"{w}.wide").is_file():
            full=observations(root/f"{w}.wide")
            assert req.items()<=full.items()
            req=full
        assert max(req)==4*10**9
        results=project(json.loads(f.read_text()),req)
        early={time:req[time] for time in req if time < json.loads(f.read_text())["first"][0]}
        if early:
            grid={}
            x=y=d=0
            for time in range(max(early)+1):
                if time in early:results.append((time,(x,y,d),early[time]))
                c=grid.get((x,y),0)
                grid[x,y]=(c+1)%len(w)
                d=(d+(1 if w[c]=="R" else -1))%4
                x+=[0,1,0,-1][d]
                y+=[1,0,-1,0][d]
        assert len(results)==len(req)
        assert all(measure==expected for t,measure,expected in results)
        count+=len(results)
        print(w,len(results),"exact physical poses")
    print("All",count,"scheduled and guard poses agree")


if __name__=="__main__":matched(Path(sys.argv[1]) if len(sys.argv)>1 else Path("../../routes/twenty/tests"))
