"""Read the required TurmiteLean sources directly from a pinned Git object."""
import subprocess as sp,sys,pathlib,re,hashlib
rev='c4ed13bae311e7c92715c306a3c8eda235ba4492'
repo=sys.argv[1]
dest=pathlib.Path(sys.argv[2])
seen=set()
def get(name):
 if name in seen:return
 seen.add(name)
 bits=sp.check_output(['git','-C',repo,'show',rev+':'+name])
 o=dest/name
 o.parent.mkdir(parents=True,exist_ok=True)
 o.write_bytes(bits)
 print(hashlib.sha256(bits).hexdigest()+'  '+name)
 for dep in re.findall(r'^(?:public )?import (TurmiteLean\.[a-zA-Z0-9_.]+)',bits.decode(),re.M):
  get(dep.replace('.','/')+'.lean')
get('lean-toolchain')
get('lakefile.toml')
get('TurmiteLean/Highways/WordWalker.lean')
get('TurmiteLean/Highways/LLRLLR.lean')
get('TurmiteLean/Highways/Recurrence.lean')
get('TurmiteLean/Parity/History.lean')
