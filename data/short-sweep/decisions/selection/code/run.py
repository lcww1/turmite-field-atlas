"""Continue only after design and predictions have been saved."""
import csv,subprocess as sp,sys,time,concurrent.futures,threading
from pathlib import Path
from hashlib import sha256
assert __debug__
for f in ['initial','locked']:
    sp.run(['shasum','-a','256','-c','plans/'+f+'.sha256'],check=True,stdout=sp.DEVNULL)
cases=list(csv.DictReader(open('plans/cases.csv')))
assert len(cases)==304
assert len(list(csv.DictReader(open('plans/landmarks.csv'))))==608
cases.sort(key=lambda r:r['digest'])
def do(item):
    idx,row=item
    w=row['word']
    log=Path('records')/(w+'.log')
    witness=log.with_suffix('.proof')
    if not log.exists():
        sp.run(['work/trial',w],check=True,stdout=sp.DEVNULL)
        (Path('work/longer')/log.name).replace(log)
    vals=log.read_text().splitlines()
    test,t,z,guard,*ans=vals[-1].split()
    snap=vals[-2].split()
    assert test=='test' and snap[:2]==['read',t]
    if ans==['none']:
        assert int(z)>2097152 and (int(t)==4000000000 or guard=='1')
        assert not witness.exists()
    else:
        if not witness.exists():
            b=sp.check_output(['work/cert',w,t,*ans])
            assert b and len(b.splitlines())==5
            witness.write_bytes(b)
        head=witness.read_text().splitlines()
        assert head[0].split()==[w,t,*ans,snap[2],*snap[5:]], (w,head[0],snap)
        assert all(len(s)==int(ans[0]) for s in head[2:])
        assert ''.join(w[int(c,36)] for c in head[3])==head[2]
    print(time.strftime('%FT%TZ',time.gmtime()),idx,w,t,*ans,guard,flush=True)
with concurrent.futures.ThreadPoolExecutor(int(sys.argv[1])) as pool:
    list(pool.map(do,enumerate(cases)))
print('complete',len(cases))
