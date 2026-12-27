"""Predict frozen connectivity and actual reads separately at five poses."""
import advance47 as a
import os,json,sys
a.Q=((46,6,2),(45,4,1),(46,5,1),(48,7,1),(-6,46,0))
a.N=("probe","entry","gate","east","north")
def main():
    dest=a.P/"forecasts/connection47.jsonl"
    if "--replay" in sys.argv:
        with dest.open()as f:
            for call,line in zip(a.stream(a.seed()),f,strict=True):
                a.check(json.loads(line)["call"]==call)
        print("Recomputed all five pose forecasts.")
        return
    with dest.open("x")as f:
        for call in a.stream(a.seed()):
            at=a.now()
            print(json.dumps(dict(at=at,call=call),separators=(",",":")),file=f,flush=True)
            os.fsync(f.fileno())
            print(at,call.get("checkpoint",call["home"]),call.get("events",[])[:3],flush=True)
if __name__=="__main__":main()
