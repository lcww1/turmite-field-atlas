"""Extract all minimum-retreat profiles and the two square failures.
The physical scorer is unchanged. Verify both output tables byte-for-byte."""
from pathlib import Path
import subprocess,gzip,shutil,csv,sys
if not __debug__:raise RuntimeError("Enable assertions")
stage=sys.argv[1]
assert stage in ("earlier","shells")
before=stage=="earlier"
rows=list(csv.DictReader(open("output/exceptions.csv")))
include=[r["area"]for r in rows if (int(r["area"])<7472366)==before]
original=Path("source/shells.cpp").read_text()
old="m==7472366||m==8063730"
assert original.count(old)==2
s=original.replace(old,"||".join("m=="+k for k in include)).replace("output/radii.csv","output/"+stage+"-profiles.csv")
if before:
    s=s.replace("157152880611ULL","129999622123ULL").replace("m==7472365","m==6679851").replace("180000000000ULL","157152880611ULL")
prefix="work/"+stage+"-profiles"
Path(prefix+".cpp").write_text(s)
subprocess.run(["clang++","-O3","-std=c++17","-mcpu=native",prefix+".cpp","-o",prefix],check=True)
with gzip.open("output/"+("start" if before else "anchor")+".bin.gz","rb")as f,open(prefix+".bin","wb")as g:shutil.copyfileobj(f,g)
with open(prefix+".bin","rb")as f,open(prefix+".csv","wb")as g,open("checks/"+stage+"-profiles.log","w")as out:
    subprocess.run([prefix],stdin=f,stdout=g,stderr=out,check=True)
    with gzip.open("output/"+stage+".csv.gz","rb")as a:
        assert a.read()==Path(prefix+".csv").read_bytes()
    print("Identical complete table for",stage,file=out)

