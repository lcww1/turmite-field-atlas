"""Cross-check all released, reduced dynamical data in a fresh directory."""
from pathlib import Path
import sys,json,zlib,hashlib,csv
import future,onsets,verify
def run(base,out):
    assert __debug__
    out.mkdir()
    future.analyse(base,out)
    info=json.loads((base/'entrance.json').read_text())
    body=zlib.decompress((base/'approach.zlib').read_bytes())
    assert len(body)==info['raw_bytes']
    assert hashlib.sha256(body).hexdigest()==info['raw_sha256']
    # Reconstruct the last mismatched clock, then independently replay the
    # interval from its initial future projection to the detection state.
    times,obs,state=onsets.backwards(base,body)
    assert times==info['onsets'] and list(state)==info['head']
    assert future.T-len(body)==times['path']-1
    future.save(out/'onsets.csv',obs)
    onsets.recount(base,body,times,state,out)
    board={(x,y):z for x,y,z in info['cells']}
    x,y,h=state
    departed=info['departed']
    for raw in body:
        old=board.get((x,y),0)
        assert old==raw
        if not old:departed+=1
        board[x,y]=old%8+1
        x,y,h=future.move(x,y,h,old)
    detection,terminal=future.read_corner(base)
    assert [x,y,h]==detection['head'] and departed==detection['departed']
    for a,b in board:
        if a>=detection['corner'][0]and b<=detection['corner'][3]:
            assert board[a,b]==terminal(a,b)
    verify.verify(out/'entrance.json',out)
    for p in out.iterdir():
        assert p.read_bytes()==(base/p.name).read_bytes(),p.name
    print('Identical reduced outputs',len(list(out.iterdir())))
if __name__=='__main__':run(Path(__file__).resolve().parent,Path(sys.argv[1]))
