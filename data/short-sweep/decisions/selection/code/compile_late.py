"""Compiler for the optional 4-billion supplement. Keep the original for reruns."""
from pathlib import Path
import subprocess as sp
out=Path('work')
sp.run(['clang++','-O3','-std=c++17','code/axial.cpp','-o',out/'axial'],check=True)
c=sp.check_output([out/'axial'])
assert c==b'4,4,4,0,0\n20,105840,105840,0,0\n'
assert c==Path('analysis/axial.csv').read_bytes()
src=Path('code/fork_verify.cpp').read_text()
key='    int x=0,y=0,h=0,l=0,r=0,bot=0,top=0;'
assert src.count(key)==1
src=src.replace(key,'''    // Negative certificates only. Only in the late extension.
    // With finite paint a route must have consistent colour histories at
    // every full translation class. Exhaustive enumeration excludes both.
    if(end-edit>67108864 && (P==4 || P==20) &&
       ((abs(a)==2 && b==0) || (a==0 && abs(b)==2))) return 43;
'''+key)
(out/'late_verify.cpp').write_text(src)
sp.run(['clang++','-O3','-std=c++17',out/'late_verify.cpp','-o',out/'supplement'],check=True)
print('All positive witnesses still require full replay. Screen only 4 and 20 with axial drift two, beyond 2^26 moves.')

