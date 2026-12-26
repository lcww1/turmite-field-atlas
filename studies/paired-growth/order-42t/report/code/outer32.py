"""Apply the same test on actual physical first switches of refreshed guards."""
from survival32 import detail,read,blocks,dump,P,need,chain
from links32 import cycle,H
from last32 import schedule
from decision32 import analyse
from walk21 import CENTRE,KEY
from ast import literal_eval
from pathlib import Path
import sys

def sources(live):
    base=Path("work/outer-sample" if live else "report/witness")
    rows=read((base if live else P)/"guard-openings.csv")
    clocks=map(int,(base/"guard-clocks.txt").read_text().splitlines())
    d=dict(zip(clocks,blocks(base/"guard-boards.bin"),strict=True))
    for row in rows:
        yield row,d[int(row["home"])]

def main(live):
    rows=[]
    known=[literal_eval(r["seed"]) for r in read("report/reference/next-loops.csv")]
    for r,d in sources(live):
        u=literal_eval(r["partner"])
        ring=cycle(d,u)
        need(len(ring)==int(r["cycle"]) and H not in ring)
        # The circuit is selected from the guard record. The query does
        # not depend on survival. Use an earlier registered seed if present.
        q=next((p for p in known if p in ring),min(ring))
        z,truth=detail(d,[q])
        k=truth["first"][0]
        need(int(r["home"])+k==int(r["clock"]))
        need(z["partner"]==r["partner"] and z["port"]==r["pose"])
        need(str(z["partner_loss"])==r["duration"] and str(z["partner_final"])==r["at_next_home"])
        need(int(r["home"])+z["length"]==int(r["next_home"]))
        a=schedule(d,[q])
        b=analyse(d,[q])
        need(len(a)==len(b)==2 and all(x["fixed"]==y["fixed"]==y["last"] for x,y in zip(a,b)))
        rows.append(dict(clock=r["clock"],home=r["home"],tracked=q,original=int(r["cycle"]),
             partner_fixed=b[0]["fixed"],target_fixed=b[1]["fixed"],**z))
        print(r["clock"],r["pose"],q,z["partner_loss"],z["target_loss"],z["partner_final"],z["target_final"])
    dump(Path("work/outer-sample") if live else P,"guard-survival",rows)
    if not rows and not live:
        header="clock,home,tracked,original,partner_fixed,target_fixed,made,correct,length,retained_nodes,swaps,open_offset,port,partner,target,same_loss,same_end,remaining,target_loss,target_at,target_size,target_back,target_final,target_closing_size,partner_loss,partner_at,partner_size,partner_back,partner_final,partner_closing_size,seen0,seen6,seen12,seen24\n"
        if "--check" in sys.argv:need((P/"guard-survival.csv").read_text()==header)
        else:(P/"guard-survival.csv").write_text(header)
    print("Guard cases",len(rows),"matched",sum(r["correct"]==1 for r in rows),
          "different losses",sum(not r["same_loss"] for r in rows))

if __name__=="__main__":
    main("--live" in sys.argv)
