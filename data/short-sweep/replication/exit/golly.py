"""Optional verification with the frozen Turmite Golly 5.0 bridge."""
import hashlib,sys,shutil,time
from future import *
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
root,scratch,out=map(Path,sys.argv[1:])
scratch.mkdir()
shutil.copytree(root/'src',scratch/'src',ignore=shutil.ignore_patterns('__pycache__'))
sys.path.insert(0,str(scratch/'src'))
import bridge
assert __debug__ and bridge.DEFAULT_GOLLY_VERSION=='5.0'
assert sha(bridge.BGOLLY)=='c63c713f83ad3a605ac09d1ae826f448fb6460ae584f568c05b89438db3551b9'
assert sha(bridge.__file__)=='70103084b4e97f924ac3c6d4ef493f5ce0e7e7d6d4a4d5cfc2eff81a581bd486'
data=json.loads((Path(__file__).with_name('entrance.json')).read_text())
clock=data['clock'];x,y,h=data['head']
board={(u,v):z%8 for u,v,z in data['cells']if z%8}
def state(t):
    cells=[[u,v,c]for (u,v),c in sorted(board.items(),key=lambda p:p[0][::-1])if c]
    return bridge.normalise(dict(format=bridge.FORMAT,rule=W,step=t,head=[x,y,h,1],cells=cells))
initial=state(clock);t=clock
result=[]
for elapsed in (0,1,2,3,P-1,P,P+1,P+2,2*P+2,11*P+2):
    while t<clock+elapsed:
        old=board.get((x,y),0);board[x,y]=(old+1)%8
        x,y,h=move(x,y,h,old);t+=1
    target=state(t)
    deadline=time.monotonic()+300
    while bridge.pressure()not in (None,1):
        assert deadline>time.monotonic()
        time.sleep(3)
    status,observed=bridge.run_golly(initial,t,scratch/str(t))
    assert status['status']=='PASS',status
    comp=bridge.compare(target,observed)
    assert comp['status']=='PASS'and target==observed,comp
    result.append(dict(absolute_clock=t,elapsed=elapsed,x=x,y=y,heading=h,projected_nonzero=len(target['cells']),sha256=bridge.digest(observed),status='PASS'))
    print(t,result[-1],flush=True)
save(out/'golly.csv',result)
