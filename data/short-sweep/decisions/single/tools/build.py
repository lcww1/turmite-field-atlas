from pathlib import Path
import sys,hashlib,os,json,time,subprocess as sp,concurrent.futures as cf,threading
root=Path.cwd()
obj=root/'work/objects'
logs=root/'work/logs'
env=dict(os.environ,LEAN_PATH=str(obj),LEAN_NUM_THREADS='1')
prefix='TurmiteLean.Highways.SingleRight'
def event(*s): print(time.strftime('%FT%TZ',time.gmtime()),*s,flush=True)
def digest(p):
    with p.open('rb')as f:return hashlib.file_digest(f,'sha256').hexdigest()
def pressure():
    return int(sp.check_output(['sysctl','-n','kern.memorystatus_vm_pressure_level'],text=True))
def timed(cmd,p):
    while pressure()>=2:time.sleep(5)
    with p.open('w')as f:
        t=time.monotonic()
        proc=sp.Popen(cmd,stdout=f,stderr=f,env=env)
        _,s,r=os.wait4(proc.pid,0)
        dt=time.monotonic()-t
        proc.returncode=os.waitstatus_to_exitcode(s)
    if proc.returncode:raise RuntimeError((cmd,p,proc.returncode))
    return dict(elapsed_s=round(dt,4),cpu_s=round(r.ru_utime+r.ru_stime,4),peak_rss_bytes=r.ru_maxrss)
def check(name):
    m=prefix+'.'+name
    p=Path(m.replace('.','/'))
    f=Path('result/lean')/p.with_suffix('.lean')
    o=obj/p.with_suffix('.olean')
    assert not o.is_symlink()
    o.parent.mkdir(parents=True,exist_ok=True)
    rec=logs/(name+'.json')
    b=logs/(name+'.build.log')
    c=logs/(name+'.replay.log')
    files=dict(source=f,object=o,build_log=b,replay_log=c)
    if rec.exists():
        x=json.loads(rec.read_text())
        assert x['module']==m and all(x[k+'_sha256']==digest(v) for k,v in files.items())
        return
    event('start',name)
    build=timed(['lean','-j1','-R','result/lean','-o',str(o),str(f)],b)
    event('built',name,build)
    replay=timed(['leanchecker','--verbose',m],c)
    assert 'replaying '+m in c.read_text().splitlines()
    d=dict(module=m,bytes=o.stat().st_size,build=build,replay=replay)
    for k,v in files.items():d[k+'_sha256']=digest(v)
    rec.with_suffix('.tmp').write_text(json.dumps(d,indent=2)+'\n')
    rec.with_suffix('.tmp').replace(rec)
    event('checked',name,replay)
