"""An alternate bounded-memory check for a large-radius polygon.
Use verify_poly's exact sector and area tests, and tile the per-site colour work.
"""
from verify_poly import *
import subprocess

def make(src):
    ex=json.loads(Path(src).read_text())
    assert ex["word"]=="LLRLRRLLLRLLLLLLRLRLL"
    forms,blocks,f,j=prepare(ex)
    assert ex["delta"]==[72,-72]
    options=candidates(forms)+[(36*x,-2592) for x in range(-72,73,4)]
    T=16000
    zones=search(forms,T,options)
    assert zones
    check_cover(forms,T,zones)
    ex.update(radius=T,zones=zones,final_block=max(g.last(T) for g in forms))
    out=Path("output/wide")/(ex["word"]+".json")
    out.write_text(json.dumps(ex,separators=(',',':'))+'\n')
    print(out,len(forms),T,len(zones),ex["final_block"],flush=True)

def validate_large(path,binary):
    ex=json.loads(Path(path).read_text())
    assert type(ex["word"]) is str and type(ex["north_in_frame"]) is int
    assert len(ex["delta"])==2 and len(ex["first"])==4
    assert all(type(i) is int for i in ex["delta"]+ex["first"]+[ex["radius"],ex["final_block"]])
    assert all(type(s) is str for row in ex["rows"] for s in row)
    forms,blocks,fixed,added=prepare(ex)
    T=ex["radius"]
    assert T>0
    check_cover(forms,T,ex["zones"])
    last=max(g.last(T) for g in forms)
    assert last==ex["final_block"] and last>=0
    shift=max(max(abs(x),abs(y)) for *_,x,y in ex["zones"])
    w=ex["word"]; t,x0,y0,h0=ex["first"]
    x=y=0; h=ex["north_in_frame"]; grid={}
    for _ in range(t):
        assert max(abs(x),abs(y))+shift<=T
        a=grid.get((x,y),0)
        grid[x,y]=(a+1)%len(w)
        h=(h+(1 if w[a]=="R" else -1))%4
        x+=D[h][0];y+=D[h][1]
    assert (x,y,h)==(x0,y0,h0)
    area=union(forms)
    assert area>0 and area==union([g for g in forms if not g.fixed and g.classes==g.den])
    with subprocess.Popen([binary],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True) as proc:
        p=proc.stdin
        print(T,last,len(w),sum(a!=0 for a in grid.values()),file=p)
        for (x,y),a in grid.items():
            if a:print(x,y,a,file=p)
        print(len(blocks),file=p)
        for (r,s),other,pts in blocks:
            dx,dy=(other[0]-r,other[1]-s) if other else (0,0)
            print(r,s,dx,dy,int(bool(other)),len(pts),file=p)
            for x,y,a in pts:print(x,y,a,file=p)
        p.close()
        checks=int(proc.stdout.read())
        assert proc.wait()==0 and checks>0
    return (w,ex['north_in_frame'],t,x0,y0,h0,*ex["delta"],fixed,added,len(forms),T,last,checks,len(ex["zones"]),str(area),str(2*area/added))

if __name__=="__main__":
    assert __debug__
    if sys.argv[1]=="make":make(sys.argv[2])
    else:
        for cert in sys.argv[2:]:
            print(*validate_large(cert,sys.argv[1]),sep=',',flush=True)
