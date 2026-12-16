"""Repeat the same parent calculations at the second anchor, changing only
the three expected clock/area literals. Run from the LLRR folder."""
from pathlib import Path
import os,subprocess,shutil
dest=Path("later")
for f in ["source","output","checks","work"]:
    (dest/f).mkdir(parents=True,exist_ok=True)
shutil.copytree("source/reference",dest/"source/reference",dirs_exist_ok=True)
for name in ("alignment_walker.hpp","horizon.cpp","build.sh"):
    shutil.copyfile("source/"+name,dest/"source"/name)
for name in ("details.cpp","pinned.py"):
    text=Path("source",name).read_text()
    for a,b in [("157152880611","179162615624"),("7472365","8063729"),("157373261512","179423882782"),("157373261513","179423882783")]:
        text=text.replace(a,b)
    (dest/"source"/name).write_text(text)
os.chdir(dest)
subprocess.run(["bash","source/build.sh","details"],check=True)
with open("checks/pinned.log","w")as f:subprocess.run(["python3","-B","source/pinned.py"],stdout=f,stderr=subprocess.STDOUT,check=True)
with open("checks/details.log","w")as f,open("work/frozen.bin","rb") as g:
    subprocess.run(["work/details"],stdin=g,stdout=f,stderr=subprocess.STDOUT,check=True)
