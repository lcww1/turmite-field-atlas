"""Separate strict-prefix registration. The original forecasts are never edited."""
from pathlib import Path
import sys,time,os,hashlib,json,datetime
import growth47 as g
from strictPrefix47 import duration
g.duration=duration
def main():
    root=Path('report/forecasts')
    proof=root/'strict'
    replay='--replay'in sys.argv
    if not replay:receipts=(root/'strict-timing.csv').open('x')
    for item in g.blocks():
        b=g.encode(item);cap=item['cap'];j=(cap-g.BEGIN)//g.BLOCK
        dest=proof/f'{cap}.json'
        if replay:assert dest.read_bytes()==b
        else:
            with dest.with_suffix('.partial').open('xb')as f:
                f.write(b);f.flush();os.fsync(f.fileno())
            dest.with_suffix('.partial').rename(dest)
            assert dest.read_bytes()==b
            h=hashlib.sha256(b).hexdigest()
            # Only the recorder samples the number of started blocks, after depositing.
            now=time.time_ns()
            live=Path(os.environ['dst'])/'block-receipts.csv'
            count=len(live.read_text().splitlines())
            print(j,cap,h,now,count,sep=',',file=receipts,flush=True);os.fsync(receipts.fileno())
            print(j,cap,count,now,h,flush=True)
if __name__=='__main__':main()
