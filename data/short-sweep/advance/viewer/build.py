"""Build the offline order explorer. Run inside the study root with sibling routes/."""
import csv,json,sys
from pathlib import Path

def load(q):
    with open(q)as f:
        return list(csv.DictReader(f))
def route(w):
    return "inputs" if len(w)==18 else "tests" if len(w)==19 else "twenty/tests"
def check(r,s):
    w=r["rule"]
    proof=(p/route(w)/(w+".proof")).read_text().splitlines()
    period=int(r["period"])
    cut=int(r["cut"])
    assert int(proof[0].split()[2])==s["period"]==period
    assert s["head"]==[0,0,0] and s["rule"]==w
    assert s["turns"]==(proof[2]*2)[cut:cut+period]
    assert s["reads"]==[int(v,20) for v in (proof[3]*2)[cut:cut+period]]
    board={(x,y):v for x,y,v in s["cells"]}
    assert len(board)==len(s["cells"])==int(r["seed_sites"])
    x=y=h=0
    for k in range(1,5):
        for c,t in zip(s["reads"],s["turns"],strict=True):
            assert board.get((x,y),0)==c and w[c]==t
            board[x,y]=(c+1)%len(w)
            h=(h+(1 if t=="R" else -1))%4
            x+=(h==1)-(h==3)
            y+=(h==0)-(h==2)
        assert [x,y,h]==[k*s["drift"][0],k*s["drift"][1],0]
    return {"word":w,"period":period,"cut":cut,"cells":s["cells"],"drift":s["drift"],"dx":int(r["dx"]),"dy":int(r["dy"]),"onset":int(r["path_onset"]),"reads":s["reads"],"proof":f"routes/{route(w)}/{w}.proof"}

p=Path(sys.argv[1]) if len(sys.argv)>1 else Path("routes")
items=[]
for r in load(p/"data/matches.csv"):
    items.append(check(r,json.loads((p/"seeds"/(r["rule"]+".json")).read_text())))
assert len(items)==16
html=Path(__file__).with_name("template.html").read_text().replace("__DATA__",json.dumps(items,separators=(",",":")))
Path("explore.html").write_text(html)
print(len(items),"orders with 4 literal seed cycles checked each, including all read colours")
if "--test" in sys.argv:
    from playwright.sync_api import sync_playwright
    with sync_playwright()as api:
        b=api.chromium.launch()
        for w in (1320,390):
            t=b.new_page(viewport={"width":w,"height":940})
            failures=[]
            t.on("pageerror",lambda e:failures.append(str(e)))
            t.goto(Path("explore.html").resolve().as_uri())
            assert t.locator("#word").text_content()==items[0]["word"]
            t.screenshot(path=f"preview-{w}.png",full_page=True)
            for i,z in enumerate(items):
                t.locator("#case").select_option(value=str(i))
                assert t.locator("#word").text_content()==z["word"]
                t.locator("#step").fill(str(z["period"]))
                assert t.locator("#current").text_content()==f'{z["period"]:,}'
                assert t.evaluate("document.documentElement.scrollWidth<=window.innerWidth")
            t.locator("#back").click()
            t.locator("#next").click()
            t.locator("#zero").click()
            assert t.locator("#current").text_content()=="0"
            assert not failures,failures
            print(w,"CSS pixels, all 16 records and controls passed")
        b.close()
