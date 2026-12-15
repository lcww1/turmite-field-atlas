"""Bounded comparison against the pinned Highway Atlas coverage register."""
import json,sys,hashlib,subprocess,io,csv
from pathlib import Path
PIN='13592433df3f1826b88122579bf0bfdd78a60628'
rule='LRRLRLLR'
def extract(repo,dest):
    assert __debug__
    hashes={}
    def read(name):
        p='data/coverage/'+name+'.csv'
        data=subprocess.check_output(['git','-C',str(repo),'show',PIN+':'+p])
        hashes[p]=hashlib.sha256(data).hexdigest()
        return csv.DictReader(io.StringIO(data.decode()))
    rows=list(read('rules'))
    assert len(rows)==65535
    entry,=[r for r in rows if r['rule']==rule]
    assert entry['status']=='finite'and entry['volunteer_number']=='150'and entry['volunteer_id']=='0'
    peers=[r for r in rows if r['period']=='1580']
    assert len(peers)==1
    peer=peers[0]
    assert (peer['rule'],peer['dx'],peer['dy'],peer['volunteer_id'])==('LLLLRRRRRLLLL','-6','6','526')
    assign,=[r for r in read('evidence/assignments')if r['number']=='150']
    assert all(v=='0'for k,v in assign.items()if k!='number')
    descriptors=[r for r in read('evidence/descriptors')if r['period']=='1580']
    histories=[r for r in read('evidence/mcnamara')if r['rule']==rule]
    assert len(histories)==4 and max(int(r['clock'])for r in histories)==10**11
    output=dict(snapshot=PIN,source_files=hashes,prior_record=entry,other_rows_period_1580=peers,assignment=assign,
              descriptors_period_1580=descriptors,mcnamara_records=histories)
    (Path(dest)/'prior.json').write_text(json.dumps(output,indent=2)+'\n')
if __name__=='__main__':extract(*sys.argv[1:])
