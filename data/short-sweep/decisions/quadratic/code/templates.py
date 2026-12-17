"""Generate the finite list of row shapes used in the recipe."""
import family as f
from pathlib import Path
d=f.templates()
def flatten(v):
    if type(v) is int:yield v
    else:
        for x in v:yield from flatten(x)
ids=sorted(set(i for name in ['left','advance','middle','return','right'] for i in flatten(d[name])))
mid=sorted(set(path[0] for r in d['middle'] for a in r for b in a for path in b))
assert len(mid)==18
with Path("Templates.lean").open("w") as z:
    z.write("import Squeeze\nnamespace Lag\nset_option maxHeartbeats 0\nset_option maxRecDepth 100000\n")
    for i in ids:
        z.write(f"def row{i} : List Int := {[x for x,h,g in f.E[i][3]]}\n")
    for tag,items,test in [('allRows',ids,'narrow'),('firstRows',mid,'bridge')]:
        z.write("def "+tag+" := ["+', '.join('row'+str(i) for i in items)+"]\n")
        z.write(f"theorem {tag}_checked : {tag}.all {test} = true := by decide +kernel\n")
    z.write("end Lag\n")
print(len(ids),"distinct row IDs,",len(mid),"first middle rows")

