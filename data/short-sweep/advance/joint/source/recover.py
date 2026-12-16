"""The old summary records an unfinished gap of length 56,283 at 120 billion.
Track area by actual discovery departures. Recover that gap without assuming
the unfinished length is an arrival clock.
"""
import gzip,csv
from pathlib import Path
with open('plans/areas.txt','w') as out:
    areas=[6376630]
    for name in ('census','later'):
        with gzip.open(f'plans/{name}.csv.gz','rt') as source:
            for z in csv.DictReader(source):
                if int(z['W'])<int(z['joint']):areas.append(int(z['area']))
    assert len(areas)==len(set(areas))==129
    for x in sorted(areas):print(x,file=out)
