"""Offline audit. Optional full runs take much longer and require a 64-bit machine."""
import argparse
import csv
from hashlib import sha256
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

if not __debug__:
    raise RuntimeError("keep assertions enabled")
root = Path(__file__).resolve().parent
roots = "LRL LRR LRLL LRRR".split()
phases = "LLLRR LLRRL LLRRR LRRLL LRRRL".split()
controls = {"LLR":18, "LLLR":52}
Q = 2**34


def records(w, kind):
    return (root / "records" / (w+"."+kind)).read_text()


def table(path):
    with (root / path).open(newline="") as f:
        return list(csv.DictReader(f))


def summary(w,kind):
    lines = records(w,kind).splitlines()
    sample,end,suffix = (row.split(",") for row in lines[-3:])
    assert all(row[1]==w for row in (sample,end,suffix))
    assert (sample[0],end[0],suffix[0])==("sample","end","suffix")
    assert sample[2:7]==end[2:7] and end[2:4]==suffix[2:4]
    assert int(end[3])-int(end[2])==int(suffix[4])+128
    if w in controls:
        assert int(suffix[8])==controls[w] and int(suffix[7])>0
    else:
        assert int(suffix[5])<128 and suffix[7:9]==["0","0"]
    return [w,kind,*end[2:8],*sample[8:10],*sample[13:19],*suffix[4:9]]


def seed(w):
    return next(x.split(",")[2:] for x in records(w,"deep").splitlines() if x.startswith("seed,"))


def independent(w):
    # Unpacked directions, complex coordinates and a sparse dictionary.
    start,x,y,d,area=map(int,seed(w))
    raw=(root/"windows"/(w+".bin")).read_bytes()
    idx=0
    data={}
    p=complex(x,y)
    directions={1j:0,1:1,-1j:2,-1:3}
    v=(1j,1,-1j,-1)[d]
    moves=bytearray()
    best=(0,0,0,0,0,0)
    for t in range(2**22+128):
        if p not in data:
            tag=(raw[idx//2] >> (4*(idx%2)))&15
            assert tag<=len(w) and (t or tag)
            idx+=1
            area+=not tag
            c=max(0,tag-1)
        else:
            prev,c=data[p]
            if c and t-prev>best[0]:
                best=(t-prev,start+prev,start+t,int(p.real),int(p.imag),c)
        data[p]=(t,(c+1)%len(w))
        v*=1j if w[c]=="L" else -1j
        p+=v
        moves.append(directions[v])
    assert len(raw)==(idx+1)//2+1 and (idx%2==0 or raw[-2]>>4==15)
    if p in data:
        assert data[p][1]+1==raw[-1]
    else:
        assert raw[-1]<=len(w)
        area+=raw[-1]==0
    line=summary(w,"tail")
    assert [start,start+len(moves),int(p.real),int(p.imag),directions[v],area]==list(map(int,line[2:8]))
    assert best==tuple(map(int,line[10:16]))
    k=int(line[17])
    assert moves.rfind(moves[-k:],0,len(moves)-1)==len(moves)-k-int(line[18])
    assert moves.rfind(moves[-k-1:],0,len(moves)-1)==-1


def endpoints():
    words=set(roots+phases+list(controls)+[w*2 for w in roots])
    for row in table("endpoints.csv"):
        w=row["rule"]
        words.remove(w)
        p=0j
        v=1j
        board={}
        for _ in range(100000):
            c=board.get(p,0)
            board[p]=(c+1)%len(w)
            v*=1j if w[c]=="L" else -1j
            p+=v
        cells=sorted(([int(z.real),int(z.imag),c] for z,c in board.items() if c),key=lambda a:(a[1],a[0]))
        head=[int(p.real),int(p.imag),[1j,1,-1j,-1].index(v),1]
        assert head+[len(cells)]==[int(row[k]) for k in ("x","y","direction","internal_state","nonzero")]
        obj=dict(format="turmite-golly-state-v1",rule=w,step=100000,head=head,cells=cells)
        assert sha256((json.dumps(obj,sort_keys=True,separators=(",",":"))+"\n").encode()).hexdigest()==row["state_sha256"]
    assert not words


def compile_tool(folder,name):
    exe=folder/name
    subprocess.run([os.environ.get("CXX","c++"),"-std=c++17","-O3",root/(name+".cpp"),"-o",exe],check=True)
    return exe


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--independent",action="store_true",help="also replay all four public windows with a separate Python implementation")
    p.add_argument("--prefixes",action="store_true",help="rerun all nine 17-billion-move blank scans")
    p.add_argument("--hunts",type=Path,help="check original private logs, save pairs and all four extensions")
    p.add_argument("--regenerate",choices=roots,help="regenerate one extension from blank, including the multi-trillion prefix")
    args=p.parse_args()
    for line in (root/"SHA256SUMS").read_text().splitlines():
        digest,f=line.split()
        assert sha256((root/f).read_bytes()).hexdigest()==digest,f
    endpoints()
    lines=[summary(w,k) for w in roots+phases+list(controls)
           for k in (["blank","deep","tail"] if w in roots else ["blank"])]
    assert lines==[list(row.values()) for row in table("summary.csv")]
    assert [(r["rule"],r["moves"],r["visited"]) for r in table("samples.csv")]==[
        (r["rule"],r["moves"],r["visited"]) for r in table("../long-hunts.csv")]
    anchors={r["rule"]:r for r in table("checkpoints.csv")}
    with tempfile.TemporaryDirectory() as name:
        work=Path(name)
        probe=compile_tool(work,"probe")
        def run(w,k,*args):
            data=subprocess.check_output([probe,w,*map(str,args)],cwd=work).decode()
            assert data==records(w,k),(w,k)
        for w in roots:
            run(w,"tail",2**22+128,root/"windows"/(w+".bin"),*seed(w))
            assert summary(w,"deep")[3:8]==summary(w,"tail")[3:8]
            assert records(w,"tail").splitlines()[-1].split(",")[-2:]==records(w,"deep").splitlines()[-1].split(",")[-2:]
            if args.independent:
                independent(w)
        for w in controls:
            run(w,"blank",2**18+128)
        ret=compile_tool(work,"returns")
        assert subprocess.check_output([ret])==(root/"returns.csv").read_bytes()
        extract=compile_tool(work,"checkpoint")
        test=work/"test.bin"
        # A small from-blank cross-check of the first-access encoding and terminal head.
        for w in roots:
            subprocess.check_output([extract,w,"@0","65664",test])
            p1=subprocess.check_output([probe,w,"65664",test,"0","0","0","0","1"]).splitlines()
            p2=subprocess.check_output([probe,w,"65664"]).splitlines()
            assert p1[-2:]==p2[-2:]
        print("Endpoints, sources, windows, controls, return tests and first-access round trips matched.",flush=True)
        if args.prefixes:
            for w in roots+phases:
                run(w,"blank",Q+128)
                print("blank",w,flush=True)
        if args.hunts:
            subprocess.run([sys.executable,"-B",root/"history.py",args.hunts],check=True)
            for line in (root/"checkpoints.sha256").read_text().splitlines():
                digest,f=line.split()
                with (args.hunts/f).open("rb") as source:
                    h=sha256()
                    for chunk in iter(lambda:source.read(2**20),b""):
                        h.update(chunk)
                assert h.hexdigest()==digest,f
            reverse=compile_tool(work,"reverse")
            assert subprocess.check_output([reverse,args.hunts/"LRR/checkpoint.bin"])==(root/"reverse.csv").read_bytes()
        if args.hunts or args.regenerate:
            digests={f:d for d,f in (line.split() for line in (root/"streams.sha256").read_text().splitlines())}
            for w in roots if args.hunts else [args.regenerate]:
                row=anchors[w]
                source=args.hunts/w if args.hunts else "@"+row["clock"]
                data=subprocess.check_output([extract,w,source,str(Q+128),test]).decode()
                values=next(line.split(",")[2:] for line in data.splitlines() if line.startswith("seed,"))
                assert values==[row[k] for k in ("clock","x","y","heading","visited")]
                assert sha256(test.read_bytes()).hexdigest()==digests[w+".bin"]
                tail=work/"tail.bin"
                run(w,"deep",Q+128,test,*values,tail)
                assert tail.read_bytes()==(root/"windows"/(w+".bin")).read_bytes()
                print("extension",w,flush=True)


if __name__=="__main__":
    main()
