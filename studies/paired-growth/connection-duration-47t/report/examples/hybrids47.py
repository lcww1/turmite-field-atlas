from duration47 import *
from pathlib import Path
import subprocess,sys,tempfile,os,csv,io
from collections import Counter
def two():
    f,d=recovered();h=f.copy()
    h[cell(A)]=h[cell(B)]=9
    t,b,_,_,_=trace_window(h,one=True);b[cell(C)]=4
    check(t==U)
    return bytearray(d),b
def produce():
    src=Path(__file__).with_name('hybrids47.cpp')
    f,g=two()
    with tempfile.TemporaryDirectory()as w:
        dst=Path(w)/'experiment'
        subprocess.run([os.getenv('CXX','c++'),'-O3','-std=c++20',src,'-o',dst],check=True)
        data=subprocess.check_output([dst],input=f+g)
    return data
def main():
    data=produce();p=Path(__file__).with_suffix('.csv')
    if '--write'in sys.argv:p.write_bytes(data)
    check(data==p.read_bytes())
    rows=list(csv.DictReader(io.StringIO(data.decode())))
    check(len(rows)==8192 and [int(r['mask'])for r in rows]==list(range(8192)))
    print('durations',Counter(int(r['cut'])for r in rows).most_common(15))
    print('cut sites',Counter((r['x'],r['y'],r['h'],r['digit'])for r in rows).most_common(8))
    print('times',len({r['cut']for r in rows}),'max',max(int(r['cut'])for r in rows),'hits',sum(r['first_read']!='0'for r in rows))
    print('unbroken',sum(r['cut']=='0'for r in rows))
if __name__=='__main__':main()
