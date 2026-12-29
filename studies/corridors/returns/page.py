"""Build the field note and the small return-path figure."""
from pathlib import Path
import re
import markdown

home = Path(__file__).resolve().parent
url = 'https://lcww1.github.io/turmite-field-atlas/studies/corridors/'
src = 'https://github.com/lcww1/turmite-field-atlas/blob/main/studies/corridors/returns/'
header = (home.parent / 'work/view.html').read_text()
header = header.replace('Field note 44', 'Field note 45').replace('How a corridor entrance regenerates · 44', 'Identical entrances with no bound on corridor length')
header = header.replace(url+'"', url+'returns/"')
header = re.sub(r'<meta name="description".*?>','<meta name="description" content="How the expanding square gives arbitrarily long finite corridors on a blank orbit, and why a 42-move passage can limit a growing view.">',header)

def diagram(r):
    width = 2*r+3
    scale = 300/width
    def project(x,y):
        return 26+(x+r+.5)*scale,46+(r-y+.5)*scale
    svg = [f'<svg viewBox="0 0 352 396" role="img" aria-label="Radius {r}, first return through column {-(1+r%2)} at row {-r-2}">',
           f'<text x="176" y="24" text-anchor="middle" fill="#f9fbec" font-size="18">Radius {r} · {"odd" if r%2 else "even"}</text>']
    for x in range(-r,r+3):
        for y in range(-r-2,r+1):
            i,j = project(x,y)
            fill = '#e5e9e0' if x>=0 else '#9bbdb5' if y>=-r else '#ffcf87'
            svg.append(f'<rect x="{i-scale/2:.2f}" y="{j-scale/2:.2f}" width="{scale-1:.2f}" height="{scale-1:.2f}" fill="{fill}"/>')
    def colour(x,y):
        if x>=0:return 0
        if x==-1:return 0 if y<0 else 2 if y==1 else 1
        if y<0:return 1 if x==-2 else 2
        return 1 if x+y==-2 else 3 if x+y==0 else 2
    cells={}
    for x,y,d,n,ink in [(0,0,1,2*r+1,'#0b796b'),(-1-r%2,-r-2,0,2*r+7,'#a53426')]:
        pts=[]
        for k in range(n+1):
            i,j=project(x,y)
            pts.append(f'{i:.2f},{j:.2f}')
            if k==n:break
            c=cells.get((x,y),colour(x,y))
            cells[x,y]=c+1
            d=(d+(1 if c in (1,2) else -1))%4
            x+=[0,1,0,-1][d]
            y+=[1,0,-1,0][d]
        assert (x,y,d)==((-(r%2),r+1,0) if n==2*r+1 else (1,-1,1))
        svg.append(f'<polyline points="{" ".join(pts)}" fill="none" stroke="{ink}" stroke-width="4" stroke-linejoin="round"/>')
        for a in [0,-1]:
            x,y=pts[a].split(',')
            svg.append(f'<circle cx="{x}" cy="{y}" r="5" stroke="{ink}" stroke-width="3" fill="{ink if a==0 else "white"}"/>')
    svg.append(f'<text x="176" y="375" fill="#ffcf87" font-size="16" text-anchor="middle">Return at (−{1+r%2}, −{r+2})</text></svg>')
    return ''.join(svg)

art=markdown.markdown((home/'README.md').read_text(),extensions=['markdown.extensions.tables','markdown.extensions.toc'])
art=re.sub(r'href="(?!https:|#)([^"]+)"',lambda m: 'href="'+src+m[1]+'"',art)
art=art.replace(src+'../theorem.md',url).replace(src+'../work/',src.replace('returns/','work/')).replace(src+'../../../REUSE.md','https://github.com/lcww1/turmite-field-atlas/blob/main/REUSE.md')
pair='<section><div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(min(270px,100%),1fr));gap:12px">'+diagram(6)+diagram(7)+'</div><p>The green path leaves the top of the target. The red path returns from below. Filled dots mark starts and hollow dots mark ends. The amber cells are the two incoming rows. The exterior journey between the paths is omitted.</p></section>'
art=art.replace('<!-- diagram -->',pair).replace('<table>','<div class="scroll"><table>').replace('</table>','</table></div>')
assert art.count('<svg ')==2
(home/'index.html').write_text(header.replace('REPORT',art))
