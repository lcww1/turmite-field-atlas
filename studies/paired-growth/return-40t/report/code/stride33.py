"""Supply regularly spaced input to the locked stride study.
The physical log also contains extra in-trip layer alerts. These remain
available for the event analyses and are excluded from this sampler."""
import dense,sys
def run(live):
    raw=dense.records
    scans=dense.sim.scans
    dense.records=lambda path:(r for r in raw(path) if r["kind"]!="A")
    dense.sim.scans=lambda:(r for r in scans() if r["kind"]!="A")
    try:dense.produce(live)
    finally:dense.records=raw;dense.sim.scans=scans
if __name__=="__main__":run("--live" in sys.argv)
