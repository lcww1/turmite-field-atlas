"""Produce only statements for Lean. The native program proposes input states."""
from pathlib import Path
import csv,sys,re,subprocess as sp,concurrent.futures as cf,threading,time,os
from build import check,event
root=Path('result/lean/TurmiteLean/Highways/SingleRight')
pref='TurmiteLean.Highways.SingleRight'
bounds={61:(724,1640,32,False),38:(662,1632,32,False),55:(792,1632,240,False),48:(780,1600,48,True),42:(725,1552,32,False)}
opt='set_option maxHeartbeats 0\nset_option maxRecDepth 200000\n'
def prepare(n):
    offset,width,span,horiz=bounds[n]
    row=next(r for r in csv.DictReader(open('result/tools/entrances.csv')) if int(r['n'])==n)
    count=int(row['completed_rights'])
    tag=f'Finite{n}'
    folder=root/tag
    folder.mkdir(exist_ok=True)
    inp=Path('.lake/finite-input')/str(n)
    inp.mkdir(exist_ok=True,parents=True)
    stride=983040
    trial=Path(f'work/proposals{n}')
    if not trial.exists():
        out=sp.check_output(['work/propose',str(inp),str(n),str(offset),str(width),str(count),str(stride)],text=True)
        trial.write_text(out)
    assert trial.read_text().split()[:4]==[row[k] for k in ['step','x','y','heading']]
    def put(dest,s):
        if dest.exists():assert dest.read_text()==s,dest
        else:dest.write_text(s)
    for i,start in enumerate(range(0,count,stride)):
        f=inp/f'{i}.txt' if i else ''
        if i: assert f.is_file()
        put(folder/f'Part{i:03}.lean',f'import {pref}.Grouping\n{opt}#quick_part srRaw{n}p{i} {n-2} {offset} "{f}" 8192 {min(stride,count-start)}\n#quick_name srNamed{n}p{i} srRaw{n}p{i}\n')
    length=i+1
    imports=''
    for g,start in enumerate(range(0,length,8)):
        ids=range(start,min(start+8,length))
        top=''.join(f'import {pref}.{tag}.Part{j:03}\n'for j in ids)
        put(folder/f'Group{g:02}.lean',top+opt+f'#quick_group srGroup{n}p{g} srNamed{n}p {start} {len(ids)}\n')
        imports+=f'import {pref}.{tag}.Group{g:02}\n'
    mod,ns=('Horizontal','Horizontal.') if horiz else ('Observe','')
    rec=next(l.strip().rstrip(',') for l in Path('work/Ledger.lean').read_text().splitlines() if l.strip().startswith('⟨'+str(n)+','+row['step']+','))
    assert rec.endswith('⟩')
    scope=pref+f'.Blank.Checked{n}'
    put(folder/'Entrance.lean',f'''import {pref}.{tag}.Part{i:03}
import {pref}.{mod}
import {pref}.Ledger
{opt}
namespace {scope}
open KernelMachine
def reading : Compression.Reading :=
  {rec}
theorem grid_ok : srNamed{n}p{i}._end.ok = true := by decide +kernel
theorem strip_ok :
    {ns}observe reading {span} {offset} (finish {n-2} srNamed{n}p{i}._end) = true := by
  decide +kernel
end {scope}
''')
    put(root/f'Checked{n}.lean',imports+f'''import {pref}.{tag}.Entrance
{opt}
#join_quick srWhole{n} srGroup{n}p {g+1} {offset}
namespace {scope}
open KernelMachine
theorem recorded : reading.Recorded :=
  {ns}confirm reading {offset} {span} {count} (by decide) srWhole{n} grid_ok strip_ok
theorem least :
    Highway (fun i => orbit (word {n-2}) ({row['step']}+i)) {row['period']} ({row['dx']},{row['dy']}) :=
  (reading.sound (by decide +kernel) recorded).2
end {scope}
''')
    return length,g+1
def run(n):
    length,ng=prepare(n)
    event('planned',n,length,ng)
    if os.getenv('PREPARE_ONLY'): return
    order=list(dict.fromkeys([length-1,0,length-2,length//2,1,*range(length-1,-1,-1)]))
    lock=threading.Lock()
    def worker(idx):
        while True:
            with lock:
                if not order: return
                key=order.pop(0) if idx<int(Path('work/cap').read_text()) else None
            if key is None:time.sleep(3);continue
            check(f'Finite{n}.Part{key:03}')
            if key==length-1:check(f'Finite{n}.Entrance')
    workers=max(11,int(Path('work/cap').read_text()))
    with cf.ThreadPoolExecutor(workers) as pool:
        list(pool.map(worker,range(workers)))
    for k in range(ng):check(f'Finite{n}.Group{k:02}')
    check(f'Checked{n}')
    event('completed',n)
if __name__=='__main__':
    for n in map(int,sys.argv[1:]):run(n)

