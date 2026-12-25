"""Compare the previous end register to the locked starting candidates."""
from register31 import Path,records,need,csv
folder=Path("report/reference")
rows=records(folder)
with (folder/"registered34.csv").open() as f:
    need(list(csv.DictReader(f))==[{k:str(v)for k,v in r.items()}for r in rows])
