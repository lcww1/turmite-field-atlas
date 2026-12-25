"""Build an offline, data-derived drawing in absolute lattice coordinates."""
from pathlib import Path
import sys
from barrier33 import seeddata,C,W,K,H,check
from observe import read
from math import log10

P=Path("report/data")
def emit(path,text):
    dst=Path("report")/path
    if "--check" in sys.argv:check(dst.read_text()==text)
    else:dst.write_text(text)

def plan():
    d,arc=seeddata()
    ring=read(P/"rim33.csv")
    shape=read(P/"inside33.csv")
    def at(q):return 320+4.5*q[0],395-4.5*q[1]
    def pt(q):return "%.2f,%.2f"%at(q)
    def line(qs,c,w):
        return f'<polyline points="{" ".join(map(pt,qs))}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linejoin="round"/>'
    def dot(q,c,w):
        x,y=at(q)
        return f'<circle cx="{x}" cy="{y}" r="{w}" fill="{c}"/>'
    def lab(q,title,dx,dy):
        x,y=at(q);u=x+dx;v=y+dy
        side="start" if dx>0 else "end"
        return (dot(q,"white",6)+dot(q,"#203843",4)+
          f'<path d="M{x} {y} L{u} {v}" stroke="#203843" stroke-width="1.25"/>'+
          f'<text x="{u+5 if dx>0 else u-5}" y="{v+5}" text-anchor="{side}" font-weight="600">{title}</text>')
    out=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 750 655" role="img" aria-labelledby="title desc" font-family="system-ui,sans-serif" font-size="16" fill="#193c42">',
      '<title id="title">Home, the 203 exit headings and the reverse route</title>',
      '<desc id="desc">A gold circuit separates the central home from the green outer route. Both west and centre are on the gold circuit. The marker is inside.</desc>',
      '<rect width="750" height="655" fill="#fffef9"/>']
    for r in shape:
        x,y=at((int(r["left"]),int(r["y"])))
        out.append(f'<rect x="{x-2.25}" y="{y-2.25}" width="{4.5*(int(r["right"])-int(r["left"])+1)}" height="4.65" fill="#f4e6cc"/>')
    out.append(line([(-55,75),(76,75),(76,-55)],"#c1c9bf",1))
    out.append(line([(-55,0),(76,0)],"#bcc9c6",1))
    out.append(line([(0,-51),(0,75)],"#bcc9c6",1))
    chain=[(int(q["x"]),int(q["y"]))for q in ring]
    out.append(line(chain+[chain[0]],"#d99130",2.6))
    out.extend(dot(z,"#783a16",1.65) for z,v in zip(chain,ring)if v["exit"]=="1")
    out.extend((line(arc,"#08776d",2.9),lab(W,"West · (−45, 46)",47,44),
        lab(H,"Home",21,-22),lab(C,"Centre · (44, 0)",-32,43),
        lab(K,"Marker · (48, 10)",-32,-35),
        '<text x="65" y="29" fill="#08776d" font-weight="700">Reverse route · 570 poses</text>',
        '<text x="320" y="558" text-anchor="middle" fill="#814519" font-weight="600">9,284 interior cells</text>',
        '<text x="320" y="584" text-anchor="middle" fill="#814519">203 possible first exits</text>',
        '<path d="M584 610 h45 M584 605 v10 M629 605 v10" stroke="#193c42" stroke-width="2"/>',
        '<text x="606" y="636" text-anchor="middle">10 cells</text>','</svg>'))
    emit("region.svg","\n".join(out)+"\n")

def waits(data):
    # At each closing home, wait to the next opening. The final opening stays.
    z=[r for r in data if r["target"]=="centre" and 31*10**12<=int(r["home"])<32*10**12]
    check(len(z)==8)
    a=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 790 346" font-family="system-ui,sans-serif" font-size="15" fill="#1d343a">',
       '<title>Actual wait until the next centre opening, measured in home trips</title>',
       '<rect width="790" height="346" fill="#fffef9"/>',
       '<text x="22" y="29" font-weight="600">Radius</text>',
       '<text x="103" y="29" font-weight="600">Trips to next opening · log scale</text>']
    for j,label in [(0,"1"),(2,"100"),(4,"10k"),(6,"1m"),(8,"100m"),(10,"10bn")]:
        x=105+48*j
        a.append(f'<path d="M{x} 43 v260" stroke="#d6dcd2"/><text x="{x}" y="327" text-anchor="middle">{label}</text>')
    for j,r in enumerate(z):
        v=int(r["wait"]); x=105+log10(v)*48;y=61+32*j
        a.append(f'<text x="75" y="{y+5}" text-anchor="end">{r["radius"]}</text><path d="M105 {y} H{x}" stroke="#38746f" stroke-width="8"/><circle cx="{x}" cy="{y}" r="5" fill="#1d484a"/><text x="757" y="{y+5}" text-anchor="end">{v:,}</text>')
    a.append('</svg>')
    emit("waits.svg","\n".join(a)+"\n")
if __name__=="__main__":plan()
