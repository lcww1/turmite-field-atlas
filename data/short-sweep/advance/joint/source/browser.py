"""Build the all-local packing explorer. Optional --test needs Playwright."""
import sys,csv,itertools,json
from pathlib import Path
from reconcile import stream
if not __debug__: raise RuntimeError("Use assertions")
rows={r["area"]:r for r in stream("output/exceptions.csv")}
lookup={}
for stage in ("earlier","shells"):
    for k,g in itertools.groupby(stream(f"output/{stage}-profiles.csv"),lambda z:z["area"]):
        assert k not in lookup
        lookup[k]=list(reversed(list(g)))
assert rows.keys()==lookup.keys() and len(rows)==15
data=[]
for k,z in sorted(rows.items(),key=lambda item:(item[1]['O']**2<=40*item[1]['sites32'],-item[1]['retreat64'],item[0])):
    g=lookup[k]
    o=[];s=[]
    a,b=z["O"],z["sites32"]
    for i,r in enumerate(g):
        assert (i,a,b)==(r['radius'],r['requests_above'],r['pool_above'])
        o.append(a);s.append(b)
        a-=r['clips'];b-=r['light']
    assert a==b==0
    quotas=[min(s[max(0,i-d)]//u for i,u in enumerate(o)if u) for d in range(13)]
    assert quotas[0]==z["quota0"] and next(i for i,q in enumerate(quotas)if q>=64)==z['retreat64']
    data.append(dict(**z,o=o,s=s))
    print(k,*quotas)
template=Path("source/packing.html").read_text()
assert template.count("__BINS__")==1
Path("packing.html").write_text(template.replace("__BINS__",json.dumps(data,separators=(",",":"))))
if "--test"in sys.argv:
    from playwright.sync_api import sync_playwright
    with sync_playwright()as api:
        b=api.chromium.launch()
        for w in [1280,390]:
            errors=[]
            p=b.new_page(viewport=dict(width=w,height=920))
            p.on("pageerror",lambda err:errors.append(str(err)))
            p.goto(Path("packing.html").resolve().as_uri())
            p.screenshot(path=f"work/packing-{w}.png",full_page=True)
            for i,z in enumerate(data):
                p.locator("#case").select_option(value=str(i))
                if i==2:p.screenshot(path=f"work/retreat-{w}.png",full_page=True)
                assert p.locator("#status").text_content()==("A radius falls short" if z["retreat64"]else "All radii pass")
                assert f"is {z['quota0']}." in p.locator("#lead").text_content()
                p.locator("#zoom").click()
                if i==2:p.screenshot(path=f"work/zoom-{w}.png",full_page=True)
                assert int(p.locator("#r").get_attribute("max"))-int(p.locator("#r").get_attribute("min"))<=44
                p.locator("#zoom").click()
                p.locator("#fit").click()
                assert p.locator("#status").text_content()=="All radii pass"
                p.locator("#reset").click()
                p.locator("#q").fill(str(z["quota0"]+1))
                assert p.locator("#status").text_content()=="A radius falls short"
                p.locator("#q").fill(str(z["quota0"]))
                assert p.locator("#status").text_content()=="All radii pass"
                p.locator("#r").fill("1")
                p.locator("#tight").click()
                assert p.evaluate("document.documentElement.scrollWidth<=window.innerWidth")
            assert not errors
            print(w,"CSS pixels. All quotas, cases and minimum retreats checked")
        b.close()
