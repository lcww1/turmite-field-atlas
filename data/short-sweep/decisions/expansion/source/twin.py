"""A second prepared 1/6 outcome for LLRLRRLL with a different lag law."""
from shrink import *
from recheck import run_low

def main():
    assert __debug__ and len(sys.argv) in (1,3)
    if len(sys.argv)==3:
        sys.path.insert(0,str(Path(sys.argv[1]).resolve()/'src'))
        import bridge
        dest=Path(sys.argv[2]).resolve()
        dest.mkdir(parents=True)
        assert bridge.DEFAULT_GOLLY_VERSION=='5.0'
    else:bridge=dest=None
    lookup={r['word']:r['positive_mass'] for r in rows('output/waves.csv')}
    candidates=[r for r in rows('output/cuts.csv') if r['target']=='LLRLRRLL'
                and r['rate']=='1/6' and lookup[r['source']]=='1/12']
    chosen=min(candidates,key=lambda r:(int(r['paint']),r['source']))
    w=chosen['source'];ex=json.loads(Path('inputs/polygons',w+'.json').read_text())
    forms,blocks,_,_=prepare(ex)
    rank,_,first,R=prelude(ex)
    _,after=touched(ex,forms,blocks,rank,first,R)
    data,seed=sweep(ex,timeline(ex),rank,after,chosen['target'])
    assert all(str(v)==chosen[k] for k,v in data.items())
    name='LLRLRRLL-1-6-b'
    Path('reduced',name+'.json').write_text(json.dumps(seed,separators=(',',':'))+'\n')
    row=dict(name=name,source=w,word=chosen['target'],rate='1/6',paint=data['paint'],original=data['original'],
             earliest=data['earliest'],cut=data['best_cut'],entrance=data['entrance'])
    save('output/twin.csv',[row])
    print('seed,last_block,step,x,y,heading,nonzero,sha256_compact_sorted_json',flush=True)
    run_low(row,bridge,dest)
if __name__=='__main__':main()
