"""Use the original three scorers on the exact state before the new gap."""
from pathlib import Path
import gzip,sys,shutil,subprocess
root=Path("source")
out=Path("work")
out.mkdir(exist_ok=True)
parts=['outward_peaks','record_laps','pending_survival']
loader=r'''
    std::string magic;
    int x0,y0,width0;
    std::cin>>magic>>run.w.time>>run.w.area>>x0>>y0>>run.w.heading>>run.w.laps>>width0;
    check(magic=="LLRR"&&width0==Walker::width&&std::cin.get()=='\n',"header");
    run.w.cell=Walker::origin+y0*width0+x0;
    std::cin.read(reinterpret_cast<char*>(run.w.board.data()),run.w.board.size());
    check(std::cin&&std::cin.get()==EOF,"length");
    check(run.w.time==157152880611ULL&&!run.w.board[run.w.cell]&&run.w.area==7472365,"state");
'''
for n in parts:
    src=(root/"reference"/f"{n}.cpp").read_text()
    assert src.count("    Run run;")==1
    (out/f"{n}.cpp").write_text(src.replace("    Run run;","    Run run;\n"+loader))
    subprocess.run(["clang++","-std=c++17","-I","source","-O3",f"work/{n}.cpp","-o",f"work/{n}"],check=True)
if "--build" in sys.argv:sys.exit(0)
with gzip.open("output/anchor.bin.gz","rb") as src, open(out/"frozen.bin","wb") as fp:
    shutil.copyfileobj(src,fp)
for n in parts:
    with open(out/"frozen.bin","rb") as fp,open(f"output/{n}.csv","w") as rows:
        subprocess.run([f"work/{n}","157373261513"],stdin=fp,stdout=rows,check=True)
    print(n,Path(f"output/{n}.csv").read_text().splitlines()[-1],flush=True)
