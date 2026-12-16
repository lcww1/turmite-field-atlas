"""Use exactly the same shell scorer until the opening of gap 7,472,366.
The two halves meet at a byte-exact checkpoint, including virgin flags."""
from pathlib import Path
import subprocess,gzip,shutil,os
if not __debug__:raise RuntimeError("Use assertions")
s=Path("source/shells.cpp").read_text()
s=s.replace("157152880611ULL","129999622123ULL").replace("m==7472365","m==6679851")
s=s.replace("180000000000ULL","157152880611ULL").replace("output/radii.csv","work/earlier-radii.csv")
mark="    assert(f&&cout.flush());"
assert s.count(mark)==1
s=s.replace(mark,r'''
    assert(t==157152880611ULL&&m==7472365&&colour[p]==0);
    ofstream restored("work/meet.bin",ios::binary);
    restored<<"LLRR "<<t<<" "<<m<<" "<<X(p)<<" "<<Y(p)<<" "<<h<<" "<<r<<" "<<W<<"\n";
    for(int j=-M;j<M;j++){
        vector<unsigned char> row(W,128);
        if(j!=-M&&j!=M-1)for(int i=1;i<W-1;i++){
            int c=colour[pos(i-M,j)];
            assert(c<=4);
            row[i]=c?c+3:0;
        }
        restored.write((char*)row.data(),W);
    }
    assert(restored.flush());
''' +mark)
Path("work").mkdir(exist_ok=True)
Path("work/earlier.cpp").write_text(s)
subprocess.run(["clang++","-std=c++17","-O3","-mcpu=native","work/earlier.cpp","-o","work/earlier"],check=True)
with gzip.open("output/start.bin.gz","rb")as f,open("work/from130.bin","wb") as g:shutil.copyfileobj(f,g)
with open("work/from130.bin","rb")as f,open("work/earlier.csv","w")as g,open("checks/earlier.log","w")as err:
    subprocess.run(["work/earlier"],stdin=f,stdout=g,stderr=err,check=True)
    with gzip.open("output/anchor.bin.gz","rb")as expected:
        assert expected.read()==Path("work/meet.bin").read_bytes()
    print("Full pose and every byte at opening 157152880611 agree",file=err)
with open("output/earlier.csv.gz","wb")as f:subprocess.run(["gzip","-nc","work/earlier.csv"],stdout=f,check=True)

