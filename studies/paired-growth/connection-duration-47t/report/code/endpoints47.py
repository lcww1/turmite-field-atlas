"""Validate the two interval boundaries without advancing beyond 47 trillion."""
from observe import *
from axis import cuts
def main():
    rows=[r for r in records('report/raw/walk')if r['kind']in('I','C')]
    assert len(rows)==101
    start,end=rows[0],rows[-1]
    # Reconstruct the first 28 moves at the beginning and the last full trip at the end.
    for r,orig,offset in [(start,start["t"]-28,28),(end,end["t"]-4,4)]:
        d=board(r);full=board(r,True);p=pose(r)
        for t in range(offset):p=undo(R,p,d)
        need(p==H,'home')
        seq=[]
        for t in range(orig,r["t"]):
            z=p[:2];seq.append((p,d[z]%10))
            need((t==orig)==(p==H),'internal home')
            p=move(R,p,d)
        need(d==board(r) and p==pose(r),'end')
        for j,(q,c) in enumerate(seq):
            if not any(v[:2]==q[:2]for v,_ in seq[j+1:]):need(full[q[:2]][1]==orig+j+1,'stamp')
        if offset==28:need(all(max(abs(x),y,-1-y)<27 for (x,y,h),_ in seq),'outer start')
        print('boundary',orig,len(seq),'moves',seq[-4:],'end',p)
    path=Path('report/resume/forty-seven-trillion')
    names='t side x y h west east south north visited off len'.split()
    r=dict(zip(names,map(int,path.with_suffix('.head').read_text().split()),strict=True),src=path.with_suffix('.bin'))
    need(r['off']==0 and r['len']==321024 and r['src'].stat().st_size==r['len'])
    need(all(r[k]==end[k]for k in names if k!='off') and pose(r)==H)
    need(board(r,True)==board(end,True) and sum(board(r).values())==47*10**12)
    need(all(0<n<=w<=r["t"] for n,w in board(r,True).values()))
    print('Full restart verified against endpoint',r['t'],pose(r))
if __name__=='__main__':main()
