"""Exploratory replay at 900M sites in a fresh directory. Keep the locked
test score unchanged. Rerun the main experiments first for baseline snapshots."""
import csv,sys,subprocess,os,shutil,gzip
from pathlib import Path
from collections import defaultdict,Counter
if not __debug__:raise RuntimeError("Enable assertions")
root=Path.cwd()
sys.path.insert(0,str(root/"source"))
from observations import read,write
from collect import load,parts
from proofs import certify
from models import predict
def perform():
    wide="--wide" in sys.argv
    dest=Path("work/expanded-wide" if wide else "work/expanded")
    for d in ["output/test","work/baseline","work/test","plans","source"]:
        (dest/d).mkdir(parents=True,exist_ok=True)
    for key in ("output/baseline.csv","output/test-proofs.csv","plans/models.json","work/frontier64","work/certificate"):
        shutil.copy2(root/key,dest/key)
    a=read('output/test.csv')
    replace={r["rule"]:r for r in a if r["state"]=="censor"}
    assert len(replace)==14
    for name in ("follow.cpp","depth.cpp","grid.hpp","parallel.hpp","build.sh"):
        shutil.copyfile(root/"source"/name,dest/"source"/name)
    f=dest/"source/follow.cpp"
    s=f.read_text()
    assert s.count("a>=50000000")==1
    f.write_text(s.replace("a>=50000000","a>=900000000"))
    if wide:
        p=dest/"source/depth.cpp"
        assert p.read_text().count("using G=Grid<16>;")==1
        p.write_text(p.read_text().replace("using G=Grid<16>;","using G=Grid<17>;"))
        f.write_text(f.read_text().replace(">=31744",">=64512"))
    for w in replace:
        fn=Path("work/baseline")/(w+".100000000.snap")
        shutil.copyfile(root/fn,dest/fn)
    prior=defaultdict(dict)
    with gzip.open("output/baseline-samples.csv.gz","rt")as g:
        for q in csv.DictReader(g):
            if q['rule'] in replace:prior[q['rule']][int(q['t'])]=q
    os.chdir(dest)
    subprocess.run(["bash","source/build.sh","follow"],check=True)
    todo=list(replace)
    for j in range(0,len(todo),3):
        subprocess.run(["work/follow","test",*todo[j:j+3]],check=True)
    proof=read("output/test-proofs.csv")
    extra={};diff=[]
    for w,r in replace.items():
        v=load("test",w,prior[w])
        extra[w]=v
        z=v[-1]
        if z["state"]=="highway":proof.append(certify(z,"test")[0])
        change=dict(cycle=r["cycle"],phase=r["phase"],**z)
        diff.append(change)
        r.update(change)
    write("output/test.csv",a)
    write("output/test-proofs.csv",proof)
    write("output/expanded.csv",diff)
    write("output/additional.csv.gz",[z for w in extra for z in extra[w]])
    idx=Counter()
    with gzip.open(root/"output/test-samples.csv.gz","rt")as old,gzip.open("output/test-samples.csv.gz","wt",newline="")as new:
        wr=csv.DictWriter(new,parts,lineterminator="\n")
        wr.writeheader()
        for row in csv.DictReader(old):
            w=row["rule"]
            if w not in replace:wr.writerow(row);continue
            v=extra[w]
            z=v[idx[w]]
            for k in "t area x y d l r b u".split():assert int(row[k])==int(z[k])
            if idx[w]==0:wr.writerows(v)
            idx[w]+=1
            if row["state"]!="censor":assert row["state"]==z["state"]
    print("Censored replays",len(extra),"overlap",sum(idx.values()),"outcomes",Counter(z["state"]for z in diff))
    predict("test")
    subprocess.run([sys.executable,"-B",str(root/"source/score.py"),"test"],check=True)
    folder=root/("wide" if wide else "supplement")
    folder.mkdir(exist_ok=True)
    for key in ("additional.csv.gz","expanded.csv","test-brier.csv","test-area-summary.csv","test-alarms.csv","test-events.csv"):
        shutil.copyfile("output/"+key,folder/key)
    for p in Path("output/test").glob("*.proof"):shutil.copyfile(p,folder/p.name)
if __name__=="__main__":perform()
