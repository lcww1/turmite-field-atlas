from pathlib import Path
import shutil,struct,csv
dst=Path('work/confirm')
dst.mkdir()
src=Path('report/input')
for f in src.iterdir():
    if f.suffix in ('.txt','.inc','.hpp'):shutil.copy2(f,dst/f.name)
r=next(r for r in csv.DictReader(Path('work/run/walk.csv').open())if int(r['t'])==42630000000000)
with Path('work/run/walk.bin').open('rb')as f:
    f.seek(int(r['off']));raw=f.read(int(r['len']))
need=sum(c for c,_ in struct.iter_unpack('<QQ',raw));assert need==42630000000000
(dst/'start.bin').write_bytes(raw)
(dst/'start.head').write_text(' '.join(r[k]for k in 't side x y h west east south north visited'.split())+' 0 '+r['len']+'\n')
code=(src/'access.cpp').read_text().replace('42000000000000ULL && p==H+2 && f==128','42630000000000ULL && p==H+2 && f==128').replace('homes=1;first=last=41999999999992ULL;',f"homes={r['homes']}ULL;first=41999999999992ULL;last={r['last']}ULL;").replace('check(t==42000000000000ULL);last=41999999999992ULL;',f"check(t==42630000000000ULL);last={r['last']}ULL;")
(dst/'access.cpp').write_text(code)
for name in ('links','focus'):
    v=[]
    for l in (src/(name+'.txt')).read_text().splitlines():
        x,y,flag,c=map(int,l.split())
        n=struct.unpack_from('<Q',raw,16*((y+76)*132+x+55))[0]
        v.append(f'{x} {y} {flag} {n%10}\n')
    (dst/(name+'.txt')).write_text(''.join(v))
print('independent continuation from',r['t'],r['last'])
