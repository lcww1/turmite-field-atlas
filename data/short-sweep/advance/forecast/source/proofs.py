"""Re-run every positive independently. Bind closure protocol to physical data."""
from observations import read,write
from pathlib import Path
import csv,sys,hashlib,subprocess,collections
def certify(row,folder):
    w=row['rule']
    assert int(row['p'])>0
    path=Path('output')/folder/(w+'.proof')
    sig=[str(row[k])for k in 'rule t p dx dy area x y d l r b u'.split()]
    if not path.exists():
        reply=subprocess.check_output(['work/certificate',*sig[:5]],text=True)
        path.write_text(reply)
    identity,stats,turns,codes,bits=path.read_text().splitlines()
    assert identity.split()==sig
    onset,pose,full,fresh,checks=map(int,stats.split())
    t,p,a=map(int,[row['t'],row['p'],row['area']])
    assert 0<=onset<=pose<=full<=fresh<=t and checks>=p
    assert len(bits)==len(turns)==len(codes)==p
    assert set(bits)<=set('01') and ''.join(w[int(v,17)]for v in codes)==turns
    assert turns not in (turns*2)[1:-1] or len(set(turns))==1 or p%2==0
    def area(h):
        assert h>=t
        q,r=divmod(h-t,p)
        return a+q*bits.count('1')+bits[:r].count('1')
    out=dict(rule=w,clock=t,period=p,dx=row['dx'],dy=row['dy'],path_onset=onset,pose_onset=pose,full_onset=full,occupancy_onset=fresh,ray_checks=checks,gain=bits.count('1'),sha256=hashlib.sha256(path.read_bytes()).hexdigest())
    return out,turns,codes,area
def physical(r):return dict(zip('t area width height x y d l r b u'.split(),map(int,r),strict=True))
def entry(which,words):
    from os import chdir
    home=Path.cwd()
    chdir('plans/classifier')
    sys.path.insert(0,str(Path.cwd()))
    import compare_orders as comp
    chdir(home)
    rows=[];evidence=[];traces=[];decisions=[];order={}
    def cycle(w):
        phases=(w[i:]+w[:i]for i in range(len(w)))
        return min(z if z[0]=='L'else z.translate(str.maketrans('LR','RL')) for z in phases)
    for w in words:
        log=Path(f'work/{which}/{w}.log').read_text().splitlines()
        for line in log:
            kind,*v=line.split()
            if kind in ('read','join'):
                last=physical(v);traces.append(dict(rule=w,kind=kind,**last))
            else:
                assert kind=='test' and int(v[0])==last['t']
                t,L,stop=map(int,v[:3])
                p,x,y=(0,0,0)if v[3]=='none' else map(int,v[3:])
                if not p:assert (L<=65536 or L>2097152) and (stop or t==4000000000)
                row=dict(rule=w,cycle=cycle(w),**last,p=p,dx=x,dy=y,guard=stop,wide_least=L or '',four_billion_area='',decision='censored' if stop else 'unresolved')
                if not p:row['four_billion_area']=last['area'] if t==4000000000 else ''
                else:
                    proof,turns,codes,area=certify(row,'prefix' if which=='prefix'else '')
                    evidence.append(proof);row['four_billion_area']=area(4000000000)
                    canonical=min(turns[i:]+turns[:i] for i in range(len(turns)))
                    first=order.setdefault(canonical,w)
                    record=comp.classify(turns)
                    row['decision']='order' if record['released']else 'same_period'if record['released_period']else'other_period'
                    check=[]
                    if record['released']:
                        n,i,(rank,k)=comp.identify(turns)
                        check.append(comp.f.compose(comp.data,n,i,rank))
                    if record['four']:
                        check.append(comp.detours.plan(record['p'],record['o'],record['k'],record['rank']))
                    shifts=[];equal=[]
                    for plan in check:
                        sample=comp.f.witness(plan,w)
                        k=(turns+turns).find(sample['turns'])
                        assert k>=0
                        shifts.append(k)
                        equal.append([int(v,17)for v in (codes+codes)[k:k+p]]==sample['reads'])
                    if len(check)==2:assert shifts[0]==shifts[1] and equal[0]==equal[1]
                    decisions.append(dict(rule=w,representative=first,**record,regenerated_shift=shifts[0] if shifts else '',same_reads=equal[0]if equal else ''))
                rows.append(row)
    assert len(rows)==len(words)
    out='output/'+which
    write(out+'-stops.csv',rows);write(out+'-proofs.csv',evidence)
    write(out+'-trace.csv.gz',traces);write(out+'-matches.csv',decisions)
    print(which,len(rows),'literal',len(set(r['cycle'] for r in rows)),'cycles',len(evidence),'resolved',len(order),'orders',collections.Counter(r['decision']for r in rows))
    print(collections.Counter((r['released'],r['four'],r['counter'],r['same_reads'])for r in decisions))
if __name__=='__main__':
    assert __debug__
    which=sys.argv[1]
    if which=='live':entry(which,[r['rule'] for r in read('plans/open.csv')])
    elif which=='prefix':entry(which,Path('plans/prefix17.txt').read_text().splitlines())
    else:
        rows=[]
        for r in read('output/'+which+'.csv'):
            if r['state']=='highway':rows.append(certify(r,which)[0])
        print(which,len(rows),'certificates')
        if rows:write('output/'+which+'-proofs.csv',rows)

