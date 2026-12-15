"""Optional figure rendering. Requires Matplotlib. Run after deriving tables."""
from pathlib import Path
import csv
import sys
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle,Polygon
from matplotlib.ticker import MultipleLocator

def read(path):
    with path.open() as f:return list(csv.DictReader(f))

ink='#182B3D'
muted='#465F72'
grid='#DDE6EC'
blue='#275794'
rust='#A4431C'
teal='#007865'
slate='#677987'

def chart(root,dest):
    tab=read(root/'panel.csv')
    lookup={(int(p['n']),int(p['K'])):p for p in tab}
    assert len(tab)==len(lookup)==29
    fixed=read(root/'fixed-tests.csv')
    pairs=read(root/'compact-pairs.csv')
    gains=read(root/'crossings.csv')
    assert sum(int(p['fixed_hit'] or 0)for p in gains)==0
    assert len(fixed)==239 and sum(int(p['full_other'])for p in fixed)==12
    plt.rcParams.update({'font.family':'DejaVu Sans','font.size':11,'text.color':ink,
      'axes.labelcolor':muted,'axes.titlecolor':ink,'ytick.color':muted,'xtick.color':muted,
      'axes.edgecolor':grid,'axes.spines.top':False,'axes.spines.right':False,
      'svg.fonttype':'path','svg.hashsalt':'gap-four','svg.image_inline':True})
    fig=plt.figure(figsize=(14,9.2),facecolor='white')
    def put(x,y,text,size=11,c=ink,b='normal'):
        fig.text(x,y,text,ha='left',va='center',fontsize=size,color=c,fontweight=b)
    put(.053,.953,'Gap four breaks the proposed growth boundary',24,ink,'bold')
    put(.053,.901,'Each decimal shows log₁₀(S₁₀₀ / S₁₀) for the longest side at 10 and 100 billion moves. A p52 cell is a period-52 highway.',12,muted)
    put(.053,.830,'Starting colour K',14,ink,'bold')
    for x,c,t in [(.258,blue,'Slow (< 0.20)'),(.402,rust,'Growing (≥ 0.20)'),(.587,teal,'Square control'),(.739,slate,'Highway control')]:
        fig.add_artist(Rectangle((x,.821),.011,.018,facecolor=c,edgecolor='none'))
        put(x+.017,.83,t,10)
    left=.157
    dx=.052
    dy=.062
    top=.747
    for k in range(15):
        fig.text(left+(k+.5)*dx,top+.035,str(k),ha='center',va='center',color=muted,fontsize=11)
    for n in (14,15):
        y=top-dy*(n-14)
        line='Expect growth' if n==14 else 'Expect slow'
        put(.053,y-.015,f'n = {n}',12,ink,'bold')
        put(.053,y-.038,line,9,muted)
        for k in range(n):
            p=lookup[n,k]
            is_exit=p['outcome']=='highway'
            text='p52' if is_exit else f"{float(p['exponent']):.3f}"
            colour=slate if is_exit else teal if p['prior']=='excluded' else blue if p['label']=='slow' else rust
            x=left+k*dx
            fig.add_artist(Rectangle((x+.0015,y-.055),dx-.003,.056,facecolor=colour,edgecolor='none'))
            fig.text(x+dx/2,y-.027,text,ha='center',va='center',color='white',fontsize=10)
            if p['correct']=='0':
                fig.add_artist(Polygon([(x+.0015,y+.001),(x+.0015,y-.014),(x+.011,y+.001)],
                   closed=True,facecolor='#FFD46B',edgecolor='none'))
    fig.add_artist(Polygon([(.054,.589),(.054,.573),(.065,.589)],closed=True,facecolor='#EAB540',edgecolor='none'))
    wrong=sum(p['correct']=='0' for p in tab)
    put(.071,.581,f'Gold corners mark the {wrong} misses among 21 forecasts. The eight controls had no forecast. Three growing starts led to square proofs.',11,muted)
    fig.add_artist(plt.Line2D([.053,.943],[.543,.543],lw=1,color=grid))
    put(.053,.498,'Two ways the side can grow',15,ink,'bold')
    put(.542,.498,'No fixed inset predicted a full match',15,ink,'bold')
    a=fig.add_axes([.087,.162,.370,.285])
    b=fig.add_axes([.583,.162,.348,.285])
    for ax in (a,b):
        ax.grid(axis='y',color=grid,lw=.8)
        ax.set_axisbelow(True)
        ax.tick_params(length=0,pad=7)
    w=lookup[14,9]['rule']
    xx=[10]
    yy=[1.]
    for p in pairs:
        if p['rule']==w and int(p['start'])>10**10:
            t=int(p['start']); s=int(p['side']); gap=int(p['gap'])
            xx.extend([t/1e9,(t+gap)/1e9])
            yy.extend([s/384,(s+1)/384])
    assert yy[-1]==750/384
    xx.append(100)
    yy.append(yy[-1])
    a.step(xx,yy,where='post',color=blue,lw=2.5)
    direct=read(root/'passage-events.csv')
    u=[10]+[int(r['t'])/1e9 for r in direct if r['K']=='6' and int(r['t'])>10**10]+[100]
    v=[1.]+[int(r['side'])/181 for r in direct if r['K']=='6' and int(r['t'])>10**10]+[306/181]
    a.step(u,v,where='post',color=teal,lw=2)
    for n,k,stem,start,dt,style in [(14,10,'square14',512319,16316,'-'),(15,10,'square',12434411,16196,'--'),(15,11,'square15-K11',519304,16316,':')]:
        p=lookup[n,k]
        side=int(p['side10'])
        high=int(p['side100'])
        first=read(root/stem/'extents.csv')
        times=[10]
        vals=[1.]
        for s in range(side+1,high+1,50):
            j,h=divmod(s-257,4)
            q=first[h*2-1] if h else None
            t=start+j*dt+128*j*(j-1)+(int(q['time'])+j*int(q['extra'])if q else 0)
            times.append(t/1e9)
            vals.append(s/side)
        a.plot(times+[100],vals+[high/side],style,color=rust if n==14 else 'white',lw=3.4 if n==14 else .8)
    a.set(xlim=(10,100),ylim=(.88,3.48),xticks=[10,25,40,55,70,85,100],xlabel='Physical moves (billions)',ylabel='Longest side / side at 10 billion')
    a.text(49,3.02,'Three square paths',ha='center',color=rust,weight='bold',fontsize=10)
    a.text(73,2.10,'n = 14, K = 9',color=blue,weight='bold',fontsize=10)
    a.text(73,1.45,'n = 15, K = 6',color=teal,weight='bold',fontsize=10)
    a.annotate('309 increases\nin 2.88M moves',xy=(39.2,1.60),xytext=(43,1.30),
               arrowprops=dict(arrowstyle='-',lw=.9,color=blue),color=blue,fontsize=9)
    b.axhline(0,color=muted,lw=1,ls='--')
    for n,k,c,m in [(14,13,blue,'o'),(15,14,teal,'s')]:
        p=lookup[n,k]
        r=next(q for q in gains if q['rule']==p['rule'])
        points=[((int(z['side'])-int(r['side10'])+1)//2,int(z['inset'])-int(r['d']))
                for z in pairs if z['rule']==p['rule']and int(z['start'])>10**10 and z['joint']=='1']
        b.scatter(*zip(*points),marker=m,s=57,c=c,label=f'n = {n}, K = {k}',edgecolor='white',lw=.7,zorder=4)
    xflags=[]
    for q in fixed:
        if q['duration']!='1':continue
        r=next(p for p in gains if p['rule']==q['rule'])
        xflags.append((int(q['side'])-int(r['side10'])+1)//2)
    b.scatter(xflags,[0]*len(xflags),marker='x',s=75,c=rust,lw=2.3,zorder=4)
    b.set(xlim=(0,43),ylim=(-10,28),xticks=[1,10,20,30,40],yticks=[-5,0,5,10,15,20,25],xlabel='Pair number after 10 billion',ylabel='Matched inset − forecast')
    b.legend(loc='upper left',fontsize=9,frameon=False,borderpad=.1,handletextpad=.3)
    b.text(15,-6.2,'×  timing only, wrong reads',color=rust,fontsize=10)
    put(.053,.063,'Both bursts end in extended pauses in side growth.',10,muted)
    put(.053,.039,'The three new square curves overlap at this scale.',10,muted)
    put(.542,.063,'Twelve of 239 pairs matched at other insets.',10,muted)
    put(.542,.039,'The third forecast (n = 14, K = 9) had no matches.',10,muted)
    fig.savefig(dest/'gap-four.svg',metadata={'Date':None})
    fig.savefig(dest/'gap-four.png',dpi=155)
    plt.close(fig)

if __name__=='__main__':
    chart(Path(sys.argv[1]),Path(sys.argv[2]))
