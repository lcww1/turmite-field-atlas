import csv,gzip
for name in ('census','later'):
    with gzip.open("plans/"+name+".csv.gz","rt") as f:
        for z in csv.DictReader(f):
            print(*(z[k] for k in ("area","opening","closing","V","H","sites32")))
