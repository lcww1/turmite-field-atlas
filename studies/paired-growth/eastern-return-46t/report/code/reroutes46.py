from pathlib import Path
import csv,sys
p=Path(__file__).resolve().parents[1]/"data"
def rows(name):
    with (p/(name+"46.csv")).open() as f:return list(csv.DictReader(f))
allrows=rows('waiting')
cases=[r for r in allrows if r["winning_approach"]=="0" and r["unchanged_prefix"]=="0"]
assert len(cases)==4 and all(int(r["closing_route_updates"])>0 for r in cases)
keys='opening close winner winning_digit winning_quota initial_offset final_offset wait closing_route_updates'.split()
out=p/'reroutes46.csv'
if '--write' in sys.argv:
    with out.open("w",newline='')as f:
        w=csv.DictWriter(f,keys,extrasaction='ignore',lineterminator='\n')
        w.writeheader();w.writerows(cases)
assert rows('reroutes')==[{k:r[k] for k in keys} for r in cases]
slowest=max((r for r in allrows if r['wait']),key=lambda r:int(r['wait']))
assert slowest==cases[0] and int(slowest['wait'])==414553245611
reads=[r for r in rows('touches')if r['opening']==slowest['opening']and r['winning_site']=='1']
assert [r['digit'] for r in reads]==list('567890')
assert int(reads[0]['clock'])-int(slowest['close'])==207
assert int(reads[-1]['clock'])-int(reads[-2]['clock'])==30451300072
print('All four initially free approaches changed. The slowest winner needed six visits.')
