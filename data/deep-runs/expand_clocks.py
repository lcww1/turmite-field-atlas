"""Expand extent-clock-ranges.csv to chronological step,side,level on stdout."""
import csv
import heapq
import sys
from pathlib import Path

def expand(row):
    side=row["side"]
    count=int(row["count"]);step=int(row["first_step"]);level=int(row["first_level"])
    stride=int(row["level_increment"]);delta=int(row["first_step_difference"])
    change=int(row["second_step_difference"])
    for _ in range(count):
        yield step,side,level
        step+=delta;delta+=change;level+=stride

def main():
    source=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).with_name("extent-clock-ranges.csv")
    with source.open() as f:
        streams=[expand(row) for row in csv.DictReader(f)]
    writer=csv.writer(sys.stdout,lineterminator="\n")
    writer.writerow(("step","side","level"))
    writer.writerows(heapq.merge(*streams))

if __name__=="__main__":main()
