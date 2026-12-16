"""Continue the slow 18-letter rule from the literal 1.16-trillion state."""
import subprocess
from pathlib import Path
if not __debug__:raise RuntimeError("Use assertions")
a=Path("source/one.cpp").read_text()
b=Path("source/two.cpp").read_text()
a=a.replace("1160000000000","1250000000000").replace("1000000000000","1160000000000")
a=a.replace("output/early.","output/next.").replace('s.load("input/1160000000000.snap");',r'''
    ifstream in("output/early.end");
    int x,y,v;
    in>>s.t>>s.n>>x>>y>>s.d;
    s.p=indexof(x,y);
    for(int k=0;k<int(s.n);k++){
        in>>x>>y>>v;
        assert(in&&v>=1&&v<=18&&!s.a[indexof(x,y)]);
        s.a[indexof(x,y)]=v;
    }
    assert(!(in>>v));
''')
a=a.replace("s.n==13369","s.n>=13369")
b=b.replace("1160000000000","1250000000000").replace("1000000000000","1160000000000")
b=b.replace("work/slow.start","output/early.end").replace("work/two.","work/again.").replace("n==13369","n>=13369")
procs=[]
for name,body in [("again",b),("forward",a)]:
    Path("work/"+name+".cpp").write_text(body)
    subprocess.run(["clang++","-std=c++17","-mcpu=native","-O3","-Isource","-I/opt/homebrew/include","work/"+name+".cpp","-L/opt/homebrew/lib","-lzstd","-lz","-o","work/"+name],check=True)
    procs.append(subprocess.Popen(["work/"+name],stderr=open("output/next.log" if name=="forward" else "work/again.log","w")))
assert [p.wait() for p in procs]==[0,0]
for suffix in ("end","events"):
    assert Path("output/next."+suffix).read_bytes()==Path("work/again."+suffix).read_bytes()
print(Path("output/next.end").read_text().splitlines()[0])

