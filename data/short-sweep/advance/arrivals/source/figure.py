"""Discovery sequence and a retrospective ranking of distinct arrivals."""
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle
from matplotlib.lines import Line2D
import csv
import front18
old,g=front18.load("input/1000000000000.snap")
record=[tuple(map(int,r))for r in csv.reader(open("output/early.events"))]
assert len(record)==13
ranks=[{k:int(v)for k,v in z.items()}for z in csv.DictReader(open("output/ranks.csv"))]
navy="#132d40";grey="#526675";blue="#205c9b";green="#007364";red="#b54018";rule="#c9d6dd"
plt.rcParams.update({"font.size":10.5,"text.color":navy,"axes.labelcolor":grey,"axes.edgecolor":rule,
 "xtick.color":grey,"ytick.color":grey,"axes.spines.top":False,"axes.spines.left":False,
 "axes.spines.right":False,"axes.titlelocation":"left"})
fig=plt.figure(figsize=(13.5,7.4))
fig.text(.05,.92,"After 325 billion moves without a new site, thirteen appear in 83 moves",fontsize=22,fontfamily="serif")
fig.text(.05,.858,"LLRLRRLLLLLLLLLLLR from blank. Discovery 13,370 is one step west of the previous discovery, still inside the old box.",fontsize=12,color=grey)
ax=fig.add_axes([.063,.205,.40,.51])
fig.text(.052,.773,"Arrival order in the burst",weight="bold",fontsize=14)
for x in range(-51,-39):
    for y in range(-19,-8):
        col="#d3e3e8" if (x,y)in g else "#f8faf9"
        if (x,y)==(-43,-11):col=red
        ax.add_patch(Rectangle((x-.48,y-.48),.96,.96,facecolor=col,edgecolor="none"))
for i,(_,t,x,y,h)in enumerate(record):
    ax.add_patch(Rectangle((x-.48,y-.48),.96,.96,facecolor=green,edgecolor="none"))
    ax.text(x,y,str(i+1),fontsize=11,weight="bold",color="white",ha="center",va="center")
ax.text(-43,-11,"0",color="white",weight="bold",ha="center",va="center")
ax.set_aspect("equal")
ax.set_xticks(range(-50,-39,2));ax.set_yticks(range(-19,-8,2))
ax.set_xlim(-51.5,-39.5);ax.set_ylim(-19.5,-8.5)
ax.tick_params(length=0)
ax.spines['bottom'].set_visible(False)
ax.legend(handles=[Line2D([],[],marker='s',color=k,ms=10,ls='none',label=s) for k,s in [(red,'Previous site'),(green,'New in order'),('#d3e3e8','Older')]],loc='upper center',bbox_to_anchor=(.5,-.079),ncol=3,frameon=False,columnspacing=1.2,handletextpad=.3)
bx=fig.add_axes([.595,.221,.315,.48])
fig.text(.504,.773,"Rank by distance from the previous discovery",weight='bold',fontsize=14)
bx.set_xlim(.74,400);bx.set_ylim(-.8,len(ranks)-.4);bx.set_xscale("log");bx.grid(axis="x",color=rule,linewidth=.7)
bx.tick_params(length=0,which="both",pad=8);bx.set_axisbelow(True)
bx.set_xticks([1,3,10,30,100,300],["1","3","10","30","100","300"]);bx.minorticks_off()
bx.set_yticks(range(len(ranks)),[f"{z['arrival']:,}"for z in reversed(ranks)])
for j,z in enumerate(reversed(ranks)):
    a,b,n=z["first_rank"],z["last_rank"],z["retained"]
    clr=green if j==0 else blue
    bx.plot([1,n],[j,j],color="#adbec6",lw=1)
    bx.scatter(n,j,s=22,color="#879ca8")
    bx.plot([a,b],[j,j],color=clr,lw=9,solid_capstyle="round")
    bx.text(b*1.15,j+.17,str(a)if a==b else f"{a}–{b}",color=clr,weight="bold",fontsize=9.5)
bx.set_xlabel("Rank among retained sites (log scale)",labelpad=10)
fig.text(.503,.717,"Discovery",fontsize=10,color=grey)
fig.text(.053,.048,"The ranking uses the first saved checkpoint before each distinct next discovery. Gray dots show candidate counts. Ties span the labelled ranks.",color=grey,fontsize=11)
fig.savefig("output/burst.png",dpi=138)

