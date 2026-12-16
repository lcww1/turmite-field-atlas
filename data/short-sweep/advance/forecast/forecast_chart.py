"""Figure using the locked scores and unweighted, time-matched diagnostic."""
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.ticker import PercentFormatter
import csv
def rows(name):
    with open("output/test-"+name+".csv")as f:return list(csv.DictReader(f))
navy="#132d40";grey="#526675";blue="#1d62a8";green="#007364";red="#b54018";rule="#c9d6dd"
plt.rcParams.update({"font.size":11,"text.color":navy,"axes.labelcolor":grey,"axes.edgecolor":rule,
 "xtick.color":grey,"ytick.color":grey,"axes.spines.top":False,"axes.spines.left":False,
 "axes.spines.right":False,"axes.titlelocation":"left"})
def clean(ax):
    ax.set_axisbelow(True);ax.tick_params(axis="both",length=0,pad=6)
    ax.grid(axis="x",color=rule,linewidth=.65);ax.spines['bottom'].set_visible(False)
fig=plt.figure(figsize=(13,6.4))
fig.text(.053,.9,"Compact exits are easier to forecast than highway timing",fontfamily="serif",fontsize=22)
fig.text(.053,.835,"5,136 held-out starts. A useful highway warning must precede the onset by more than 10 million moves.",color=grey,fontsize=12)
left=fig.add_axes([.20,.235,.29,.425]);right=fig.add_axes([.68,.235,.25,.425])
for ax in [left,right]:clean(ax)
fig.text(.054,.727,"Reduction in prediction error",weight="bold",fontsize=14)
fig.text(.549,.727,"Share of windows flagged",weight="bold",fontsize=14)
fig.text(.054,.674,"Relative change in cycle-weighted Brier score",fontsize=10.8,color=grey)
fig.text(.549,.674,"128 onsets compared with time-matched controls",fontsize=10.8,color=grey)
scores={r["task"]:r for r in rows("brier")}
left.set_xlim(0,41);left.set_ylim(-.7,2.7);left.set_xticks([0,10,20,30,40]);left.xaxis.set_major_formatter(PercentFormatter(100,decimals=0))
left.set_yticks([2,1,0],["One failed grade","Two in a row","Highway timing"])
for j,key in enumerate(["first","pair","window-time"]):
    r=scores[key];v=-100*float(r["difference"])/float(r["reference"])
    left.barh(2-j,v,height=.38,color=green if j<2 else red)
    if j==2:left.scatter([v],[2-j],color=red,s=24,zorder=3,clip_on=False)
    left.text(v+1.1,2-j,(f"{v:.1f}%"if j<2 else f"{v:.3f}%"),va="center",weight="bold",color=navy)
tab={(int(z['j']),z['kind']):z for z in rows('alarms')}
right.set_ylim(-.62,1.62);right.set_xlim(0,45)
right.set_xticks([0,10,20,30,40]);right.xaxis.set_major_formatter(PercentFormatter(100,decimals=0))
right.set_yticks([1,0],["Historical alarm","Risk flag"])
for j,k in enumerate(["alarm","flag"]):
    n=int(tab[0,"event"]["count"])
    a=int(tab[0,"event"][k])/n
    b=sum(int(tab[i,"event"]["count"])*int(tab[i,"control"][k])/int(tab[i,"control"]["count"])for i in range(1,16))/n
    for y,v,col in [(1.145-j,a,blue),(.855-j,b,"#879daa")]:
        right.barh(y,100*v,color=col,height=.22)
        right.text(100*v+1,y,f"{v:.1%}",va="center",weight="bold",fontsize=10)
for x,c,s in [(.68,blue,"Onsets"),(.79,"#879daa","Controls")]:
    fig.add_artist(plt.Rectangle((x,.166),.012,.016,transform=fig.transFigure,color=c))
    fig.text(x+.017,.164,s,fontsize=10,color=grey)
fig.text(.053,.082,"Grade forecasts use training prevalence as the reference. Highway timing uses elapsed time. Longer bars on the left mean greater improvement.",fontsize=10.1,color=grey)
fig.text(.053,.042,"The right panel weights control rates by the number of onsets at each forecast time. Windows with short leads or unknown outcomes are omitted.",fontsize=10.1,color=grey)
fig.savefig("forecast.png",dpi=145)

