"""Census figure and final-piece diagnostic, using integer comparisons first."""
from reconcile import stream
from pathlib import Path
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.ticker import FuncFormatter
navy="#132d40";grey="#526675";blue="#1d62a8";green="#007364";red="#b54018";rule="#c9d6dd"
plt.rcParams.update({"font.size":11,"text.color":navy,"axes.labelcolor":grey,"axes.edgecolor":rule,
 "xtick.color":grey,"ytick.color":grey,"axes.spines.top":False,"axes.spines.left":False,
 "axes.spines.right":False,"axes.titlelocation":"left","svg.fonttype":"none","svg.hashsalt":"llrr16"})
def clean(ax):
    ax.set_axisbelow(True)
    ax.tick_params(axis="both",length=0,pad=7)
    ax.grid(axis="y",color=rule,linewidth=.65)
def census():
    import gzip,csv
    with gzip.open("output/scores.csv.gz","rt")as f: rows=list(csv.DictReader(f))
    t=np.array([int(z["closing"]) for z in rows])/1e9
    assert len(t)==65587
    fig=plt.figure(figsize=(13.6,6.9))
    fig.text(.056,.903,"Two gaps exceed the available light area",fontfamily="serif",fontsize=23)
    fig.text(.056,.84,"Blank LLRR through 180 billion moves. Each dot is one completed gap with positive older gain. A ratio above one fails.",color=grey,fontsize=11.8)
    for j,(metric,title,col) in enumerate([("ratio_direct","Direct test      5V² / (11s₃₂)",blue),
                                          ("ratio_joint","Joint test      35(3L² + 4H²) / (132s₃₂)",green)]):
        ax=fig.add_axes([.08+j*.478,.209,.401,.503])
        clean(ax)
        ax.set_title(title,fontsize=13,weight="bold",pad=17)
        y=np.array([float(r[metric]) for r in rows])
        ax.set_xlim(-2,182);ax.set_ylim(0,2.22)
        ax.set_xticks([0,30,60,90,120,150,180])
        ax.set_yticks([0,.5,1,1.5,2])
        ax.axvspan(130,182,color="#eef4f7",zorder=-4)
        ax.axhline(1,color=red,lw=1.2)
        ax.scatter(t,y,s=5,c=col,alpha=.56,edgecolors="none",rasterized=True)
        for label,xy,tid in [("1,434,966",(42,1.27),1434966),("7,472,366",(84,2.01 if j else 1.67),7472366),("8,063,730",(104,1.51 if j else .66),8063730)]:
            i=next(i for i,z in enumerate(rows) if int(z["area"])==tid)
            color=red if y[i]>1 else navy
            ax.scatter([t[i]],[y[i]],marker="o",s=44,facecolors=color,edgecolors="white",linewidth=1,zorder=5)
            ax.annotate(f"{label}\n{y[i]:.3f}",xy=(t[i],y[i]),xytext=xy,color=color,
                arrowprops=dict(arrowstyle="-",color=color,linewidth=.75,shrinkB=5,shrinkA=3),
                fontsize=9.8,va="center",fontweight=700 if y[i]>1 else 400)
        ax.set_xlabel("Closing time (billions of moves)",labelpad=11)
    fig.text(.056,.045,"Labels give the opening area and the demand ratio. Shading starts at the previous 130-billion cutoff. Both denominators use all light sites.",fontsize=10.6,color=grey)
    fig.savefig("output/census.png",dpi=145);plt.close(fig)
def last():
    rows=list(stream("output/terminal.csv"))
    t=np.arange(len(rows))
    s=np.array([z["sites32"]for z in rows])
    v=np.array([z["V"]for z in rows]);h=np.array([z["H"]for z in rows])
    d=(5*v*v+10)//11;j=(35*(3*(v-h)**2+4*h*h)+131)//132
    fig=plt.figure(figsize=(13,6.3))
    fig.text(.059,.899,"The last partial lap supplies the missing area",fontfamily="serif",fontsize=23)
    fig.text(.059,.832,"At opening area 1,434,966 both tests fail at the last north-facing return. The remaining 21,625 moves add 4,358 net light sites.",fontsize=11.45,color=grey)
    fmt=FuncFormatter(lambda z,_:f"{z:,.0f}")
    for ix,rect,lim,high,xlabel,label in [
        (0,[.113,.219,.422,.468],(0,21625),(207050,212250),"Moves since the last north-facing return","The last partial lap"),
        (1,[.655,.219,.29,.468],(-2330,-1810),(210680,211020),"Moves relative to gap closure","Detail of the two crossings")]:
        ax=fig.add_axes(rect)
        clean(ax)
        ax.set_xlim(*lim);ax.set_ylim(*high)
        ax.set_title(label,weight="bold",pad=16)
        xs=t if not ix else t-t[-1]
        ax.plot(xs,s,color=navy,linewidth=2.25,label="Available light sites")
        ax.step(xs,d,where="post",color=blue,lw=1.5,label="Direct requirement")
        ax.step(xs,j,where="post",color=green,lw=1.55,label="Joint requirement")
        ax.set_xlabel(xlabel,labelpad=11)
        ax.yaxis.set_major_formatter(fmt);ax.xaxis.set_major_formatter(fmt)
        if ix==0:
            ax.set_xticks([0,5000,10000,15000,20000])
            ax.legend(loc="upper left",frameon=False,fontsize=9.9)
        else:
            ax.set_xticks([-2300,-2150,-2000,-1850])
            for i,col,pos in [(19487,blue,(-2280,210875)),(19637,green,(-2035,210967))]:
                ax.scatter(xs[i],s[i],s=43,color=col,zorder=5,edgecolors="white")
                ax.annotate(f"{xs[i]:,}",xy=(xs[i],s[i]),xytext=pos,color=col,
                     arrowprops=dict(arrowstyle="-",lw=.8,color=col,shrinkB=4))
    fig.text(.06,.05,"At every plotted time the counts are recomputed for the truncated interval. Only the right endpoint of the full plot closes the discovery gap.",color=grey,fontsize=10.5)
    fig.savefig("output/terminal.png",dpi=145);plt.close(fig)
if __name__=="__main__":
    census();last()
