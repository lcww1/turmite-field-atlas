"""Check each departure template once and compress it into envelopes for Boxes.lean.
Requires a pinned decisions/ directory and a fresh output directory.
"""
import json
import sys
from collections import defaultdict
from pathlib import Path

if not __debug__:
    raise RuntimeError("Run with assertions enabled")
root = Path(sys.argv[1]) / "expansion"
dest = Path(sys.argv[2])
sys.path.insert(0, str(root / "source"))
from polygon import prepare


def envelopes(name, word, F, H, A, C, q, B, X, Y):
    ex = json.loads((root / "inputs/forks" / (name+".json")).read_text())
    seed = json.loads((root / "fork_seeds" / ("fork-"+name+".json")).read_text())
    assert ex["word"] == name and ex["first"][1:] == [X, Y, 1]
    assert ex["delta"] == [q, -q] and seed["rule"] == word
    assert seed["head"] == [0,0,0,1] and seed["step"] == 0
    assert not any(x==y and x>=0 for x,y,c in seed["cells"])
    assert len({(x,y) for x,y,c in seed["cells"]}) == len(seed["cells"])
    assert all(0<c<len(word) for x,y,c in seed["cells"])
    _, pieces, ft, inc = prepare(ex)
    assert (ft, inc)==(F,2*H)
    groups={}
    f=a=0
    anchors=[]
    count=0
    for r,s,points in pieces:
        # The translated copy k has offset (n-k)r+ks. Every fixed piece
        # can use s=r and k=0. Every moving copy has k<n.
        p=len(points) if s else 0
        end=s or r
        assert all(abs(i)==q for i in (*r,*end))
        assert r[0]==end[0] or r[1]==end[1]
        for i,(x,y,old) in enumerate(points):
            count+=1
            t=f+i
            assert -B<=x<=B and -B<=y<=B and x<X+q
            assert old<21 and name[old]==word[old%len(word)]
            if (t,a) in ((0,0),(4,0),(C,A)):
                assert p==0 and (x,y)==(X,Y) and r==(q,-q)
                anchors.append((t,a,old))
                label="marker"+str(t)
            elif t>C and a>=A:
                label="late"
            else:
                assert (0<t<4 and a+p==0) or (4<t<C and a+p<=A)
                assert x<X or y>Y
                label=("first" if t<4 else "middle")+("W" if x<X else "N")
            key=(label,r,end)
            # Time intercept, block slope, copy length and two base coordinates.
            if key not in groups:
                groups[key]=[t,t,a,a,p,x,x,y,y]
            g=groups[key]
            g[0]=min(t,g[0]);g[1]=max(t,g[1])
            g[2]=min(a,g[2]);g[3]=max(a,g[3]);g[4]=max(p,g[4])
            g[5]=min(x,g[5]);g[6]=max(x,g[6])
            g[7]=min(y,g[7]);g[8]=max(y,g[8])
        if s:
            a+=len(points)
        else:
            f+=len(points)
    assert (f,a)==(F,2*H)
    assert count==F+2*H
    assert anchors==[(0,0,0),(4,0,1),(C,A,2)]
    rows=[]
    for (label,r,s),g in groups.items():
        if label.startswith("middle"):
            assert g[3]+g[4]<=A
        rows.append("⟨"+", ".join(map(str,(*g,*r,*s)))+"⟩")
    print(word, len(seed["cells"]), "painted, positive diagonal empty including origin,",
          count, "base departures,",len(rows),"envelopes, markers",anchors)
    return "def cover"+str(len(word))+" : List Box := [\n  "+",\n  ".join(rows)+"]\n"


b16=envelopes("LLRLRRLLLRLLLLRRLLLLL","LLRLRRLLLRLLLLRR",34944,432,144,5776,6,282,191,-258)
b18=envelopes("LLRLRRLLLRLRRRRRRRLLR","LLRLRRLLLRLRRRRRRR",841248,9216,768,34984,24,1115,1080,-957)
(dest/"Envelopes.lean").write_text("""import Boxes

namespace TurmiteLean.Highways.Memory.Square

"""+b16+"\n"+b18+"""
set_option maxHeartbeats 4000000 in
theorem valid16 : cover16.all (check s16) = true := by decide +kernel

set_option maxHeartbeats 4000000 in
theorem valid18 : cover18.all (check s18) = true := by decide +kernel

end TurmiteLean.Highways.Memory.Square
""")
