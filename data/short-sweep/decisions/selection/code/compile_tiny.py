"""Additional negative filter for the last exploratory extension only."""
from pathlib import Path
import subprocess as sp
import csv,io
out=Path('work')
sp.run(['clang++','-O3','-std=c++17','code/tiny.cpp','-o',out/'tiny'],check=True)
c=sp.check_output([out/'tiny'])
assert c==Path('analysis/tiny.csv').read_bytes()
rows=list(csv.DictReader(io.StringIO(c.decode())))
assert [int(row['P']) for row in rows]==list(range(2,21,2))
assert all(int(row['compatible'])==0 for row in rows)
src=Path('code/fork_verify.cpp').read_text()
key='    int x=0,y=0,h=0,l=0,r=0,bot=0,top=0;'
assert src.count(key)==1
src=src.replace(key,'''    // The finite-paint obstruction was checked for all drift directions.
    if(end-edit>67108864 && P%2==0 && P<=20 && edited.size()==21 &&
       edited.substr(0,9)=="LLRLRRLLL") return 43;
'''+key)
(out/'tinyscreen.cpp').write_text(src)
sp.run(['clang++','-O3','-std=c++17',out/'tinyscreen.cpp','-o',out/'screen'],check=True)
