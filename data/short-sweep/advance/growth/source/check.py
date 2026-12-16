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
        assert len(results)==len(req)
        assert all(measure==expected for t,measure,expected in results)
        count+=len(results)
        print(w,len(results),"exact physical poses")
    print("All",count,"scheduled and guard poses agree")


def irregular():
    with gzip.open("output/columns.csv.gz","rt") as f:
        old=[{k:int(v) for k,v in row.items()} for row in csv.DictReader(f)]
    with gzip.open("output/entries.csv.gz","rt") as f:
        new=[{k:int(v) for k,v in row.items()} for row in csv.DictReader(f)]
    assert len(old)==19922 and len(new)==30000
    for i,(x,z) in enumerate(zip(old,new)):
        for name in ("column","start_y","clock","visited"):
            assert x[name]==z[name]
        assert x["steps"]==new[i+1]["clock"]-z["clock"]
        assert x["new_sites"]==new[i+1]["visited"]-z["visited"]
    assert new[19922]==dict(column=19923,clock=3999922349,start_y=-19882,visited=396435697,heading=1)
    for index,z in enumerate(new):
        x=index+1
        assert x==z["column"] and z["heading"]==1
        if x>=123:
            m=x-123
            assert z["start_y"]==41-x
            assert z["visited"]==29797+m*(x+122)-21*((m+1)//2)-28*(m//2)
    print("Entries through 19923 agree. Prospective checks",len(new)-19923,"passed")
    print("Last entry",new[-1])
    # An affine duration for every residue would imply these second differences vanish.
    dt=[y["clock"]-x["clock"] for x,y in zip(new,new[1:])]
    surviving=[q for q in range(1,9901) if all(dt[j]-2*dt[j-q]+dt[j-2*q]==0 for j in range(len(dt)-100,len(dt)))]
    print("Clock widths surviving 100 second differences",surviving[:25],len(surviving))


if __name__=="__main__":
    matched(Path(sys.argv[1]) if len(sys.argv)>1 else Path("../routes/tests"))
    irregular()
