from check34 import *
def packet(items):
    d={t:q for t,v,k,q in items}
    calls=[r for r in data("advance34.jsonl") if r["call"]["type"]=="event"]
    v=next(i for i,r in enumerate(calls) if any(a[0]=="centre" and a[2]=="read" for a in r["call"]["events"]))
    keep=[calls[i]for i in (0,v-2,v-1,v)]
    last=None
    for r in keep:
        c=r['call'];t=c['home'];f=d[t]
        need(c['before']==sha(f))
        if t!=last:r['digits']=[''.join(map(str,f[k:k+132]))for k in range(0,len(f),132)]
        last=c['end']
    p=P/'examples/centre34.json'
    s=json.dumps(keep,indent=1)+'\n'
    if '--check' in sys.argv:need(p.read_text()==s)
    else:p.write_text(s)
if __name__=='__main__':
    a,*_=extract(P/'data','current')
    packet(a)
