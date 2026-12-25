"""Retrospective first switch of the complete registered guard.
Conditioned on upper/lower reflection, checked on all trips by halves.cpp.
The local table is rebuilt on demand with no training paths."""
from all33 import original,cuts,R,seed,digitfield,need,Path,sys,json,subprocess

def forecast():
    u,field=cuts(R,seed())
    d=digitfield(field)
    guard=original()
    v=bytearray(132*76)
    for x,y,h in guard["ports"]:
        need(0<=y<76 and not v[y*132+55+x])
        v[y*132+55+x]=h+1
    need(sum(x>0 for x in v)==193)
    words=subprocess.run(["work/tile33"],input=d[len(v):]+v,stdout=subprocess.PIPE,check=True).stdout.split()
    rank,home,clock,x,y,h,c,calls,skipped,steps,distinct,most=map(int,words)
    return dict(start=u,rank=rank,trips=rank+1,home=u+home,opening=u+clock,pose=[x,y,h],
           digit=c,calls=calls,internal=skipped,exterior_reads=steps,distinct=distinct,most=most)
if __name__=="__main__":
    result=forecast()
    print(result)
    path=Path("report/data/tile33.json")
    if "--check" in sys.argv:need(result==json.loads(path.read_text()))
    else:path.write_text(json.dumps(result,indent=2)+"\n")
